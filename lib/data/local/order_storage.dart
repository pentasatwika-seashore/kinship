import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';

/// Persists order history. Newest order first.
class OrderStorage {
  static const String _ordersKey = 'kinship.orders.v1';
  static const String _seededKey = 'kinship.orders.seeded.v1';

  Future<List<Order>> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return <Order>[];

    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      final List<Order> orders = decoded
          .map((dynamic e) => Order.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      orders.sort((Order a, Order b) => b.placedAt.compareTo(a.placedAt));
      return orders;
    } catch (error) {
      debugPrint('OrderStorage: discarding unreadable history ($error)');
      await prefs.remove(_ordersKey);
      return <Order>[];
    }
  }

  Future<void> write(List<Order> orders) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _ordersKey,
      jsonEncode(orders.map((Order o) => o.toMap()).toList()),
    );
  }

  /// Demo orders are seeded exactly once so "My Orders" is never empty on a
  /// fresh install. Reviewers can see all three statuses immediately.
  Future<bool> hasSeededDemoOrders() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> markDemoOrdersSeeded() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seededKey, true);
  }

  Future<void> clear() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ordersKey);
    await prefs.remove(_seededKey);
  }
}
