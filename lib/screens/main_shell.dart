import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../state/cart_controller.dart';
import '../state/shell_controller.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'my_orders_screen.dart';

/// Holds the three primary tabs.
///
/// An [IndexedStack] keeps each tab alive, so scroll position in the product
/// list and any in-progress state survives tab switches.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShellController.instance,
      builder: (BuildContext context, Widget? _) {
        final ShellTab tab = ShellController.instance.tab;
        return Scaffold(
          body: IndexedStack(
            index: tab.index,
            children: const <Widget>[
              HomeScreen(),
              CartScreen(),
              MyOrdersScreen(),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: NavigationBar(
              selectedIndex: tab.index,
              onDestinationSelected: (int index) =>
                  ShellController.instance.open(ShellTab.values[index]),
              destinations: const <Widget>[
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront_rounded),
                  label: 'Shop',
                ),
                NavigationDestination(
                  icon: _CartIcon(selected: false),
                  selectedIcon: _CartIcon(selected: true),
                  label: 'Cart',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Orders',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Cart tab icon with a live count badge.
class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartController.instance,
      builder: (BuildContext context, Widget? _) {
        final int count = CartController.instance.itemCount;
        return Badge.count(
          count: count,
          isLabelVisible: count > 0,
          backgroundColor: AppColors.clay,
          textColor: Colors.white,
          textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          child: Icon(
            selected ? Icons.shopping_bag_rounded : Icons.shopping_bag_outlined,
            color: selected ? AppColors.pine : null,
          ),
        );
      },
    );
  }
}
