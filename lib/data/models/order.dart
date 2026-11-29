import 'package:flutter/foundation.dart';

import '../../core/app_config.dart';
import 'delivery_address.dart';

/// How the shopper paid. COD is always available; UPI is simulated.
enum PaymentMethod {
  cod('Cash on Delivery', 'Pay in cash when your order arrives'),
  upi('UPI', 'GPay, PhonePe, Paytm or any UPI app');

  const PaymentMethod(this.label, this.description);

  final String label;
  final String description;
}

PaymentMethod paymentMethodFromKey(String? key) {
  return PaymentMethod.values.firstWhere(
    (PaymentMethod m) => m.name == key,
    orElse: () => PaymentMethod.cod,
  );
}

/// Fulfilment status. The app simulates a warehouse, so the status is derived
/// from how long ago the order was placed rather than being stored.
enum OrderStatus {
  placed('Placed'),
  processing('Processing'),
  delivered('Delivered');

  const OrderStatus(this.label);

  final String label;
}

/// A frozen snapshot of a product at the moment of purchase. Prices are copied,
/// not referenced, so later catalogue edits never rewrite order history.
@immutable
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageAsset,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String name;
  final String imageAsset;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'productId': productId,
        'name': name,
        'imageAsset': imageAsset,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  factory OrderLine.fromMap(Map<String, dynamic> map) => OrderLine(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? 'Product',
        imageAsset: map['imageAsset'] as String? ?? '',
        unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      );
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.itemTotal,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.address,
    this.upiId,
  });

  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final double itemTotal;
  final double deliveryFee;
  final double total;
  final PaymentMethod paymentMethod;
  final DeliveryAddress address;

  /// Only set for UPI orders — useful on the order details screen.
  final String? upiId;

  int get itemCount =>
      lines.fold<int>(0, (int sum, OrderLine l) => sum + l.quantity);

  String get itemsSummary {
    if (lines.isEmpty) return 'No items';
    final String first = lines.first.name;
    if (lines.length == 1) return first;
    return '$first +${lines.length - 1} more';
  }

  /// The simulated fulfilment timeline.
  OrderStatus statusAt([DateTime? now]) {
    final Duration age = (now ?? DateTime.now()).difference(placedAt);
    if (age >= AppConfig.deliveredAfter) return OrderStatus.delivered;
    if (age >= AppConfig.processingAfter) return OrderStatus.processing;
    return OrderStatus.placed;
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'placedAt': placedAt.toIso8601String(),
        'lines': lines.map((OrderLine l) => l.toMap()).toList(),
        'itemTotal': itemTotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'paymentMethod': paymentMethod.name,
        'address': address.toMap(),
        'upiId': upiId,
      };

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] as String? ?? 'UNKNOWN',
        placedAt: DateTime.tryParse(map['placedAt'] as String? ?? '') ??
            DateTime.now(),
        lines: (map['lines'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic e) => OrderLine.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        itemTotal: (map['itemTotal'] as num?)?.toDouble() ?? 0,
        deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0,
        total: (map['total'] as num?)?.toDouble() ?? 0,
        paymentMethod: paymentMethodFromKey(map['paymentMethod'] as String?),
        address: DeliveryAddress.fromMap(
          Map<String, dynamic>.from(map['address'] as Map? ?? <String, dynamic>{}),
        ),
        upiId: map['upiId'] as String?,
      );
}
