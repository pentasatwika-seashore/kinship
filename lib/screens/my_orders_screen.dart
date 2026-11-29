import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/models/order.dart';
import '../state/order_controller.dart';
import '../state/shell_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_card.dart';
import 'order_detail_screen.dart';

/// Screen 5 — order history.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: OrderController.instance,
      builder: (BuildContext context, Widget? _) {
        final List<Order> orders = OrderController.instance.orders;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My orders'),
            actions: <Widget>[
              if (orders.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text(
                      '${orders.length} order${orders.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: orders.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  message:
                      'Once you place an order you will be able to track it '
                      'here, from placed to delivered.',
                  actionLabel: 'Browse products',
                  onAction: () => ShellController.instance.open(ShellTab.shop),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Order order = orders[index];
                    return OrderCard(
                      order: order,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              OrderDetailScreen(order: order),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
