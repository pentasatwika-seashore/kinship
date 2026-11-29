import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';

/// Price breakdown card shared by the cart and checkout screens, so the two can
/// never disagree about what the shopper pays.
class BillDetails extends StatelessWidget {
  const BillDetails({
    super.key,
    required this.itemTotal,
    required this.deliveryFee,
    required this.total,
    this.itemCount,
  });

  final double itemTotal;
  final double deliveryFee;
  final double total;
  final int? itemCount;

  @override
  Widget build(BuildContext context) {
    final bool freeDelivery = deliveryFee == 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Bill details',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _row(
            label: itemCount == null ? 'Items total' : 'Items total ($itemCount)',
            value: formatMoney(itemTotal),
          ),
          const SizedBox(height: 10),
          _row(
            label: 'Delivery fee',
            value: freeDelivery ? 'FREE' : formatMoney(deliveryFee),
            valueColor: freeDelivery ? AppColors.success : AppColors.ink,
          ),
          const SizedBox(height: 10),
          _row(label: 'Platform fee', value: 'FREE', valueColor: AppColors.success),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          Row(
            children: <Widget>[
              const Text(
                'Total payable',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                formatMoney(total),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.pine,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row({
    required String label,
    required String value,
    Color valueColor = AppColors.ink,
  }) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
