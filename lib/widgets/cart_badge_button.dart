import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../state/cart_controller.dart';

/// Bag icon with a live item-count badge. Listens to the cart itself so callers
/// never have to rebuild their whole screen when a quantity changes.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key, this.onTap, this.color = AppColors.ink});

  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartController.instance,
      builder: (BuildContext context, Widget? _) {
        final int count = CartController.instance.itemCount;
        return IconButton(
          onPressed: onTap,
          tooltip: 'Cart',
          icon: Badge.count(
            count: count,
            isLabelVisible: count > 0,
            backgroundColor: AppColors.clay,
            textColor: Colors.white,
            textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            child: Icon(Icons.shopping_bag_outlined, color: color),
          ),
        );
      },
    );
  }
}
