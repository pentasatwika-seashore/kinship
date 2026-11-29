import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../core/pricing.dart';
import '../data/local/order_storage.dart';
import '../data/models/cart_item.dart';
import '../data/models/delivery_address.dart';
import '../data/models/order.dart';
import '../data/product_repository.dart';
import 'cart_controller.dart';

/// Owns order placement and order history.
class OrderController extends ChangeNotifier {
  OrderController._();

  static final OrderController instance = OrderController._();

  final OrderStorage _storage = OrderStorage();

  List<Order> _orders = <Order>[];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// Newest first.
  List<Order> get orders => List<Order>.unmodifiable(_orders);

  bool get isEmpty => _orders.isEmpty;

  Order? byId(String id) {
    for (final Order order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<void> load() async {
    _orders = await _storage.read();
    if (_orders.isEmpty && !await _storage.hasSeededDemoOrders()) {
      _orders = _demoOrders();
      await _storage.markDemoOrdersSeeded();
      await _storage.write(_orders);
    }
    _isLoaded = true;
    notifyListeners();
  }

  /// Creates the order from a cart snapshot: totals are frozen, the cart is
  /// emptied, and the new order goes to the top of the history.
  Future<Order> placeOrder({
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    required DeliveryAddress address,
    String? upiId,
  }) async {
    if (items.isEmpty) {
      throw StateError('Cannot place an order with an empty cart');
    }

    final double itemTotal = items.fold<double>(
      0,
      (double sum, CartItem item) => sum + item.lineTotal,
    );
    final double deliveryFee = Pricing.deliveryFeeFor(itemTotal);
    final String id = _generateOrderId();

    final Order order = Order(
      id: id,
      placedAt: DateTime.now(),
      lines: items
          .map((CartItem item) => OrderLine(
                productId: item.product.id,
                name: item.product.name,
                imageAsset: item.product.imageAsset,
                unitPrice: item.product.price,
                quantity: item.quantity,
              ))
          .toList(),
      itemTotal: itemTotal,
      deliveryFee: deliveryFee,
      total: itemTotal + deliveryFee,
      paymentMethod: paymentMethod,
      address: address,
      upiId: upiId,
    );

    _orders = <Order>[order, ..._orders];
    notifyListeners();
    await _storage.write(_orders);

    CartController.instance.clear();
    return order;
  }

  /// Unique, human-readable id: KIN-261128-4821
  String _generateOrderId() {
    final String stamp = DateFormat('yyMMdd').format(DateTime.now());
    for (int attempt = 0; attempt < 20; attempt++) {
      final int suffix = 1000 + (DateTime.now().microsecond + attempt * 137) % 9000;
      final String candidate = 'KIN-$stamp-$suffix';
      if (byId(candidate) == null) return candidate;
    }
    return 'KIN-$stamp-${DateTime.now().millisecondsSinceEpoch % 9999}';
  }

  /// Two realistic orders so the Orders tab demonstrates every status on a
  /// fresh install.
  List<Order> _demoOrders() {
    final DateTime now = DateTime.now();
    return <Order>[
      _demoOrder(
        id: 'KIN-${DateFormat('yyMMdd').format(now.subtract(const Duration(minutes: 22)))}-5127',
        placedAt: now.subtract(const Duration(minutes: 22)),
        productIds: const <String>['p-keyboard', 'p-mug'],
        paymentMethod: PaymentMethod.upi,
        upiId: 'aarav@okhdfcbank',
      ),
      _demoOrder(
        id: 'KIN-${DateFormat('yyMMdd').format(now.subtract(const Duration(days: 3, hours: 4)))}-8842',
        placedAt: now.subtract(const Duration(days: 3, hours: 4)),
        productIds: const <String>['p-headphones', 'p-tshirt', 'p-sunglasses'],
        paymentMethod: PaymentMethod.cod,
      ),
    ];
  }

  Order _demoOrder({
    required String id,
    required DateTime placedAt,
    required List<String> productIds,
    required PaymentMethod paymentMethod,
    String? upiId,
  }) {
    final List<OrderLine> lines = <OrderLine>[];
    for (final String productId in productIds) {
      final product = ProductRepository.byId(productId);
      if (product == null) continue;
      lines.add(OrderLine(
        productId: product.id,
        name: product.name,
        imageAsset: product.imageAsset,
        unitPrice: product.price,
        quantity: 1,
      ));
    }
    final double itemTotal =
        lines.fold<double>(0, (double sum, OrderLine l) => sum + l.lineTotal);
    final double deliveryFee = Pricing.deliveryFeeFor(itemTotal);
    return Order(
      id: id,
      placedAt: placedAt,
      lines: lines,
      itemTotal: itemTotal,
      deliveryFee: deliveryFee,
      total: itemTotal + deliveryFee,
      paymentMethod: paymentMethod,
      address: const DeliveryAddress(
        fullName: 'Aarav Sharma',
        phone: '9876543210',
        line1: '42, Lakeview Residency, MG Road',
        city: 'Vijayawada',
        pincode: '520010',
      ),
      upiId: upiId,
    );
  }

  @visibleForTesting
  Future<void> resetForTest({bool seed = false}) async {
    _orders = seed ? _demoOrders() : <Order>[];
    _isLoaded = true;
    await _storage.clear();
    notifyListeners();
  }
}
