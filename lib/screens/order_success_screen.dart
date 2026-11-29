import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../data/models/order.dart';
import '../state/shell_controller.dart';
import '../widgets/order_status_chip.dart';

/// Screen 4 — order confirmation.
class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final Order order;

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.2, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToTab(ShellTab tab) {
    Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
    ShellController.instance.open(tab);
  }

  @override
  Widget build(BuildContext context) {
    final Order order = widget.order;
    final bool isCod = order.paymentMethod == PaymentMethod.cod;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _goToTab(ShellTab.shop);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
            children: <Widget>[
              Center(
                child: ScaleTransition(
                  scale: _scale,
                  child: Container(
                    height: 96,
                    width: 96,
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 52,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: <Widget>[
                    const Text(
                      'Order placed successfully',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCod
                          ? 'Your order is confirmed. Keep the exact amount '
                              'ready for delivery.'
                          : 'Payment received. We are getting your order ready.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              _OrderIdCard(order: order),
              const SizedBox(height: 14),
              _DetailsCard(order: order),
              const SizedBox(height: 26),
              FilledButton(
                onPressed: () => _goToTab(ShellTab.orders),
                child: const Text('View my orders'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _goToTab(ShellTab.shop),
                child: const Text('Continue shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The generated order id, front and centre, with a copy action.
class _OrderIdCard extends StatelessWidget {
  const _OrderIdCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.pineTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.pine.withAlpha(40)),
      ),
      child: Row(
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
                const SizedBox(height: 4),
                Text(
                  order.id,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.pine,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy order ID',
            icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.pine),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: order.id));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Order ID copied')),
                );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          _row('Items', '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}'),
          const Divider(height: 1),
          _row('Payment method', order.paymentMethod.label),
          const Divider(height: 1),
          _row(
            order.paymentMethod == PaymentMethod.cod ? 'Amount payable' : 'Amount paid',
            formatMoney(order.total),
            valueColor: AppColors.pine,
          ),
          const Divider(height: 1),
          _row('Placed on', DateFormat('d MMM yyyy, h:mm a').format(order.placedAt)),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Deliver to',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '${order.address.fullName}\n${order.address.singleLine}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: <Widget>[
                const Text(
                  'Status',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
                const Spacer(),
                OrderStatusChip(status: order.statusAt(), dense: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color valueColor = AppColors.ink}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
