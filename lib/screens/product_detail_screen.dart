import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../data/models/product.dart';
import '../state/cart_controller.dart';
import '../state/shell_controller.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/quantity_stepper.dart';

/// Optional extra screen: tapping a card opens this page.
///
/// It is not in the required list, but a listing where cards are not tappable
/// feels broken, and it gives the description and ratings somewhere to live.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: 330,
            backgroundColor: AppColors.cream,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: _CircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
                tooltip: 'Back',
              ),
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: CartBadgeButton(
                    onTap: () {
                      Navigator.of(context).popUntil((Route<void> r) => r.isFirst);
                      ShellController.instance.open(ShellTab.cart);
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-image-${product.id}',
                child: Image.asset(product.imageAsset, fit: BoxFit.cover),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.cream,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 23,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pine,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${product.reviewCount} ratings',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        formatMoney(product.price),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatMoney(product.mrp),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (product.discountPercent > 0)
                        Text(
                          '${product.discountPercent}% off',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text(
                    'About this item',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.55,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _Reassurance(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _DetailActionBar(product: product),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        iconSize: 19,
        icon: Icon(icon, color: AppColors.ink),
      ),
    );
  }
}

class _Reassurance extends StatelessWidget {
  const _Reassurance();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.pineTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: <Widget>[
          Expanded(
            child: _ReassuranceItem(
              icon: Icons.local_shipping_outlined,
              label: 'Free delivery\nabove ₹999',
            ),
          ),
          Expanded(
            child: _ReassuranceItem(
              icon: Icons.autorenew_rounded,
              label: '7-day\nreturns',
            ),
          ),
          Expanded(
            child: _ReassuranceItem(
              icon: Icons.verified_user_outlined,
              label: 'Secure\npayments',
            ),
          ),
        ],
      ),
    );
  }
}

class _ReassuranceItem extends StatelessWidget {
  const _ReassuranceItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, size: 20, color: AppColors.pine),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: AppColors.pine,
          ),
        ),
      ],
    );
  }
}

/// Sticky purchase bar: Add to cart, or a stepper + "Go to cart" once added.
class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: CartController.instance,
          builder: (BuildContext context, Widget? _) {
            final CartController cart = CartController.instance;
            final int quantity = cart.quantityOf(product.id);

            if (quantity == 0) {
              return FilledButton.icon(
                onPressed: () {
                  cart.add(product);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${product.name} added to cart'),
                        duration: const Duration(seconds: 2),
                        action: SnackBarAction(
                          label: 'View cart',
                          onPressed: () {
                            Navigator.of(context)
                                .popUntil((Route<void> r) => r.isFirst);
                            ShellController.instance.open(ShellTab.cart);
                          },
                        ),
                      ),
                    );
                },
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
                label: const Text('Add to cart'),
              );
            }

            return Row(
              children: <Widget>[
                QuantityStepper(
                  quantity: quantity,
                  maxQuantity: CartController.maxQuantityPerLine,
                  onIncrement: () => cart.increment(product.id),
                  onDecrement: () => cart.decrement(product.id),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((Route<void> r) => r.isFirst);
                      ShellController.instance.open(ShellTab.cart);
                    },
                    child: const Text('Go to cart'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
