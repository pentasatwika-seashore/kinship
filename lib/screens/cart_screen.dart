import 'package:flutter/material.dart';

import '../core/app_config.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../data/models/cart_item.dart';
import '../state/cart_controller.dart';
import '../state/shell_controller.dart';
import '../widgets/bill_details.dart';
import '../widgets/cart_line_tile.dart';
import '../widgets/empty_state.dart';
import 'checkout_screen.dart';

/// Screen 2 — the shopping cart.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartController.instance,
      builder: (BuildContext context, Widget? _) {
        final CartController cart = CartController.instance;
        final List<CartItem> items = cart.items;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Your cart'),
            actions: <Widget>[
              if (items.isNotEmpty)
                TextButton(
                  onPressed: () => _confirmClear(context),
                  child: const Text('Clear'),
                ),
            ],
          ),
          body: items.isEmpty
              ? EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Your cart is empty',
                  message:
                      'Add a few things you like and they will show up here. '
                      'Your cart is saved on this device.',
                  actionLabel: 'Start shopping',
                  onAction: () => ShellController.instance.open(ShellTab.shop),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: <Widget>[
                    _DeliveryProgress(
                      remaining: cart.amountToFreeDelivery,
                      subtotal: cart.subtotal,
                    ),
                    const SizedBox(height: 14),
                    for (final CartItem item in items) ...<Widget>[
                      Dismissible(
                        key: ValueKey<String>('cart-${item.product.id}'),
                        direction: DismissDirection.endToStart,
                        background: _DismissBackground(),
                        onDismissed: (_) => _removeWithUndo(context, item),
                        child: CartLineTile(
                          item: item,
                          onIncrement: () => cart.increment(item.product.id),
                          onDecrement: () => cart.decrement(item.product.id),
                          onRemove: () => _removeWithUndo(context, item),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    BillDetails(
                      itemTotal: cart.subtotal,
                      deliveryFee: cart.deliveryFee,
                      total: cart.total,
                      itemCount: cart.itemCount,
                    ),
                    const SizedBox(height: 16),
                    const _SafeCheckoutNote(),
                  ],
                ),
          bottomNavigationBar:
              items.isEmpty ? null : _CheckoutBar(cart: cart),
        );
      },
    );
  }

  void _removeWithUndo(BuildContext context, CartItem item) {
    CartController.instance.remove(item.product.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.product.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => CartController.instance.restore(item),
          ),
        ),
      );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear your cart?'),
        content: const Text('All items will be removed from your cart.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear cart'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) CartController.instance.clear();
  }
}

/// Shows how far the shopper is from free delivery.
class _DeliveryProgress extends StatelessWidget {
  const _DeliveryProgress({required this.remaining, required this.subtotal});

  final double remaining;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final bool achieved = remaining <= 0;
    final double progress =
        (subtotal / AppConfig.freeDeliveryThreshold).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: achieved ? const Color(0xFFEAF3EE) : AppColors.clayTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                achieved
                    ? Icons.check_circle_rounded
                    : Icons.local_shipping_outlined,
                size: 17,
                color: achieved ? AppColors.success : AppColors.clay,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  achieved
                      ? 'Free delivery unlocked on this order'
                      : 'Add ${formatMoney(remaining)} more for free delivery',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: achieved ? AppColors.success : AppColors.clay,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.white.withAlpha(150),
              valueColor: AlwaysStoppedAnimation<Color>(
                achieved ? AppColors.success : AppColors.clay,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE7E4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.delete_outline_rounded, color: Color(0xFFB3261E), size: 20),
          SizedBox(width: 6),
          Text(
            'Remove',
            style: TextStyle(
              color: Color(0xFFB3261E),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SafeCheckoutNote extends StatelessWidget {
  const _SafeCheckoutNote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.lock_outline_rounded, size: 13, color: AppColors.muted),
        SizedBox(width: 5),
        Text(
          'Your cart is saved on this device',
          style: TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// Sticky total + checkout action.
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart});

  final CartController cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${cart.itemCount} item${cart.itemCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatMoney(cart.total),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  cart.deliveryFee == 0 ? 'Free delivery' : 'incl. delivery',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: cart.deliveryFee == 0
                        ? AppColors.success
                        : AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) =>
                        CheckoutScreen(items: cart.items.toList()),
                  ),
                );
              },
              child: const Text('Proceed to checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
