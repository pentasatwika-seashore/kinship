import 'package:flutter/foundation.dart';

import '../product_repository.dart';
import 'product.dart';

/// One product plus the quantity the shopper picked.
@immutable
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  /// Only the id and quantity are persisted. The rest is rehydrated from the
  /// catalogue, so a price change or a re-ordered list can never leave a stale
  /// copy in local storage.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'productId': product.id,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) {
    final Product? product =
        ProductRepository.byId(map['productId'] as String? ?? '');
    if (product == null) {
      throw StateError('Unknown product in stored cart');
    }
    final int quantity = (map['quantity'] as num?)?.toInt() ?? 1;
    return CartItem(product: product, quantity: quantity < 1 ? 1 : quantity);
  }
}
