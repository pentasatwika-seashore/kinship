import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../core/pricing.dart';
import '../data/local/cart_storage.dart';
import '../data/models/cart_item.dart';
import '../data/models/product.dart';

/// The one place cart data lives.
///
/// It is a [ChangeNotifier] rather than a provider/riverpod object because the
/// assignment only needs a single shared store; widgets listen with the built-in
/// `ListenableBuilder` and keep their own UI state in `setState`. No third-party
/// state-management package involved.
class CartController extends ChangeNotifier {
  CartController._();

  static final CartController instance = CartController._();

  static const int maxQuantityPerLine = 10;

  final CartStorage _storage = CartStorage();

  /// Insertion-ordered so the cart never reshuffles while the shopper is
  /// tapping plus/minus.
  final Map<String, CartItem> _items = <String, CartItem>{};

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  UnmodifiableListView<CartItem> get items =>
      UnmodifiableListView<CartItem>(_items.values.toList(growable: false));

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  /// Total number of units, i.e. what the badge shows.
  int get itemCount => _items.values.fold<int>(
        0,
        (int sum, CartItem item) => sum + item.quantity,
      );

  /// Distinct products in the cart.
  int get lineCount => _items.length;

  double get subtotal => _items.values.fold<double>(
        0,
        (double sum, CartItem item) => sum + item.lineTotal,
      );

  double get deliveryFee => Pricing.deliveryFeeFor(subtotal);

  double get total => subtotal + deliveryFee;

  double get amountToFreeDelivery => Pricing.amountToFreeDelivery(subtotal);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  bool contains(Product product) => _items.containsKey(product.id);

  Future<void> load() async {
    final List<CartItem> stored = await _storage.read();
    _items
      ..clear()
      ..addEntries(stored.map(
        (CartItem item) => MapEntry<String, CartItem>(item.product.id, item),
      ));
    _isLoaded = true;
    notifyListeners();
  }

  /// Adds one unit, or increments an existing line.
  void add(Product product, {int quantity = 1}) {
    final CartItem? existing = _items[product.id];
    if (existing == null) {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    } else if (existing.quantity < maxQuantityPerLine) {
      _items[product.id] = existing.copyWith(quantity: existing.quantity + quantity);
    }
    _commit();
  }

  void setQuantity(String productId, int quantity) {
    final CartItem? existing = _items[productId];
    if (existing == null) return;
    if (quantity <= 0) {
      remove(productId);
      return;
    }
    _items[productId] = existing.copyWith(
      quantity: quantity.clamp(1, maxQuantityPerLine),
    );
    _commit();
  }

  void increment(String productId) => setQuantity(productId, quantityOf(productId) + 1);

  void decrement(String productId) => setQuantity(productId, quantityOf(productId) - 1);

  void remove(String productId) {
    if (_items.remove(productId) == null) return;
    _commit();
  }

  /// Used by the "Undo" action after a line is removed.
  void restore(CartItem item) {
    _items[item.product.id] = item;
    _commit();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _commit();
  }

  void _commit() {
    notifyListeners();
    // Persistence is fire-and-forget: the UI should never wait on disk.
    unawaited(_storage.write(items.toList(growable: false)));
  }

  /// Test hook — resets in-memory state between unit tests.
  @visibleForTesting
  void resetForTest() {
    _items.clear();
    _isLoaded = false;
    notifyListeners();
  }
}
