import 'package:flutter/foundation.dart';

/// A catalogue product. Immutable and cheap to pass around.
@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviewCount,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final String description;

  /// Selling price in rupees.
  final double price;

  /// Struck-through list price in rupees.
  final double mrp;

  final double rating;
  final int reviewCount;

  /// Bundled asset path — the app works fully offline.
  final String imageAsset;

  int get discountPercent {
    if (mrp <= price) return 0;
    return (((mrp - price) / mrp) * 100).round();
  }

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
