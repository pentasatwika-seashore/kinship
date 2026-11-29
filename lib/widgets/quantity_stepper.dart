import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Shared +/- control used on product cards, the cart and the product page.
///
/// At quantity 1 the minus icon becomes a delete icon, which is a small detail
/// shoppers expect: it makes "reduce to zero" explicit instead of surprising.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
    this.maxQuantity = 10,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool compact;
  final int maxQuantity;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 26 : 36;
    final bool canIncrement = quantity < maxQuantity;

    return Container(
      height: size,
      decoration: BoxDecoration(
        color: AppColors.pineTint,
        borderRadius: BorderRadius.circular(size / 2),
        border: Border.all(color: AppColors.pine.withAlpha(38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            size: size,
            tooltip: quantity == 1 ? 'Remove from cart' : 'Decrease quantity',
            onPressed: onDecrement,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 6),
            child: SizedBox(
              width: compact ? 18 : 26,
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 12.5 : 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pine,
                ),
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            size: size,
            tooltip: canIncrement ? 'Increase quantity' : 'Maximum reached',
            onPressed: canIncrement ? onIncrement : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final double size;
  final VoidCallback? onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.52,
            color: enabled ? AppColors.pine : AppColors.muted.withAlpha(90),
          ),
        ),
      ),
    );
  }
}
