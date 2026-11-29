import 'models/product.dart';

/// Dummy catalogue. A real build would fetch this from an API; the repository
/// boundary means swapping in `http` later touches only this file.
abstract final class ProductRepository {
  static const List<Product> _products = <Product>[
    Product(
      id: 'p-headphones',
      name: 'Aura Wireless Headphones',
      category: 'Audio',
      description:
          'Over-ear comfort with 40 hours of playback and active noise '
          'cancellation. Memory-foam cushions and a foldable frame make it an '
          'easy travel companion.',
      price: 3999,
      mrp: 5999,
      rating: 4.6,
      reviewCount: 1284,
      imageAsset: 'assets/images/headphones.jpg',
    ),
    Product(
      id: 'p-smartwatch',
      name: 'Pulse Fit Smartwatch',
      category: 'Wearables',
      description:
          'A 1.8" AMOLED display with heart-rate, SpO2 and sleep tracking. '
          'Battery lasts a week on a single charge and it is 5ATM water '
          'resistant.',
      price: 4499,
      mrp: 6999,
      rating: 4.4,
      reviewCount: 932,
      imageAsset: 'assets/images/smartwatch.jpg',
    ),
    Product(
      id: 'p-sneakers',
      name: 'Cloudstep Running Shoes',
      category: 'Footwear',
      description:
          'A breathable knit upper on a cushioned foam midsole. Light enough '
          'for daily runs, stable enough for the gym.',
      price: 2799,
      mrp: 3999,
      rating: 4.5,
      reviewCount: 2140,
      imageAsset: 'assets/images/sneakers.jpg',
    ),
    Product(
      id: 'p-backpack',
      name: 'Daybreak Laptop Backpack',
      category: 'Bags',
      description:
          'A padded 15.6" laptop sleeve, water-resistant canvas and a separate '
          'shoe pocket. Designed for the daily commute.',
      price: 1899,
      mrp: 2599,
      rating: 4.3,
      reviewCount: 651,
      imageAsset: 'assets/images/backpack.jpg',
    ),
    Product(
      id: 'p-tshirt',
      name: 'Everyday Cotton Tee',
      category: 'Apparel',
      description:
          'Combed cotton with a relaxed fit that holds its shape after '
          'washing. Pre-shrunk and garment dyed for a soft, worn-in feel.',
      price: 699,
      mrp: 999,
      rating: 4.2,
      reviewCount: 3310,
      imageAsset: 'assets/images/tshirt.jpg',
    ),
    Product(
      id: 'p-sunglasses',
      name: 'Tortoise Classic Sunglasses',
      category: 'Accessories',
      description:
          'Hand-polished acetate frames with polarised lenses and 100% UV400 '
          'protection. Comes with a hard case and cleaning cloth.',
      price: 1299,
      mrp: 1999,
      rating: 4.1,
      reviewCount: 428,
      imageAsset: 'assets/images/sunglasses.jpg',
    ),
    Product(
      id: 'p-speaker',
      name: 'Boom Mini Bluetooth Speaker',
      category: 'Audio',
      description:
          'Punchy 10W sound in a palm-sized body. IPX7 waterproof, 12 hours of '
          'playback and true wireless stereo pairing.',
      price: 1799,
      mrp: 2499,
      rating: 4.4,
      reviewCount: 1876,
      imageAsset: 'assets/images/speaker.jpg',
    ),
    Product(
      id: 'p-mug',
      name: 'Sage Ceramic Mug Set',
      category: 'Home',
      description:
          'Two stoneware mugs with a matte glaze and a comfortable handle. '
          'Microwave and dishwasher safe, 350ml each.',
      price: 899,
      mrp: 1299,
      rating: 4.7,
      reviewCount: 512,
      imageAsset: 'assets/images/mug.jpg',
    ),
    Product(
      id: 'p-keyboard',
      name: 'Nomad 65 Mechanical Keyboard',
      category: 'Accessories',
      description:
          'A hot-swappable 65% board with gasket mounting, PBT keycaps and '
          'Bluetooth for three devices. Quiet linear switches out of the box.',
      price: 5499,
      mrp: 7499,
      rating: 4.8,
      reviewCount: 743,
      imageAsset: 'assets/images/keyboard.jpg',
    ),
    Product(
      id: 'p-lamp',
      name: 'Arc Desk Lamp',
      category: 'Home',
      description:
          'An adjustable arc arm with three colour temperatures and a dimmer. '
          'Matte black finish, weighted base, USB-C powered.',
      price: 1499,
      mrp: 2199,
      rating: 4.3,
      reviewCount: 289,
      imageAsset: 'assets/images/lamp.jpg',
    ),
  ];

  static List<Product> get all => List<Product>.unmodifiable(_products);

  static Product? byId(String id) {
    for (final Product p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Categories in catalogue order, prefixed with "All" for the filter row.
  static List<String> get categories {
    final List<String> ordered = <String>['All'];
    for (final Product p in _products) {
      if (!ordered.contains(p.category)) ordered.add(p.category);
    }
    return ordered;
  }

  /// Simple, predictable search across name and category.
  static List<Product> search({String query = '', String category = 'All'}) {
    final String q = query.trim().toLowerCase();
    return _products.where((Product p) {
      final bool matchesCategory = category == 'All' || p.category == category;
      final bool matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }
}
