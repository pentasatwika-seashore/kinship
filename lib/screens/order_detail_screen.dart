import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../data/models/order.dart';
import '../widgets/bill_details.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/section_header.dart';

/// Drill-down from the order list: status timeline, items, address, payment.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final OrderStatus status = order.statusAt();

    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'ORDER ID',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            order.id,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.pine,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OrderStatusChip(status: status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Placed on ${DateFormat('d MMM yyyy, h:mm a').format(order.placedAt)}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                _StatusTimeline(status: status),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Items (${order.itemCount})'),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: <Widget>[
                for (final OrderLine line in order.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            line.imageAsset,
                            height: 52,
                            width: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                line.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Qty ${line.quantity} · ${formatMoney(line.unitPrice)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatMoney(line.lineTotal),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Delivery address'),
          SurfaceCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.pineTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    size: 19,
                    color: AppColors.pine,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        order.address.fullName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        order.address.singleLine,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '+91 ${order.address.phone}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Payment'),
          SurfaceCard(
            child: Row(
              children: <Widget>[
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.pineTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    order.paymentMethod == PaymentMethod.cod
                        ? Icons.payments_outlined
                        : Icons.qr_code_2_rounded,
                    size: 19,
                    color: AppColors.pine,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        order.paymentMethod.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (order.upiId != null && order.upiId!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          order.upiId!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  order.paymentMethod == PaymentMethod.cod ? 'Pay on delivery' : 'Paid',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: order.paymentMethod == PaymentMethod.cod
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Bill details'),
          BillDetails(
            itemTotal: order.itemTotal,
            deliveryFee: order.deliveryFee,
            total: order.total,
            itemCount: order.itemCount,
          ),
        ],
      ),
    );
  }
}

/// Three-step fulfilment strip driven by [Order.statusAt].
class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.status});

  final OrderStatus status;

  static const List<String> _captions = <String>[
    'We received your order',
    'Packed and on the way',
    'Delivered to you',
  ];

  @override
  Widget build(BuildContext context) {
    final int currentIndex = OrderStatus.values.indexOf(status);

    return Column(
      children: <Widget>[
        for (int i = 0; i < OrderStatus.values.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == OrderStatus.values.length - 1 ? 0 : 10,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      height: 22,
                      width: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= currentIndex
                            ? OrderStatusChip.colorFor(OrderStatus.values[i])
                            : AppColors.line,
                      ),
                      child: Icon(
                        i < currentIndex
                            ? Icons.check_rounded
                            : OrderStatusChip.iconFor(OrderStatus.values[i]),
                        size: 12,
                        color: i <= currentIndex ? Colors.white : AppColors.muted,
                      ),
                    ),
                    if (i != OrderStatus.values.length - 1)
                      Container(
                        width: 2,
                        height: 18,
                        color: i < currentIndex ? AppColors.success : AppColors.line,
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          OrderStatus.values[i].label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: i == currentIndex
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: i <= currentIndex
                                ? AppColors.ink
                                : AppColors.muted,
                          ),
                        ),
                        Text(
                          _captions[i],
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
