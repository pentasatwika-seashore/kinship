import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';

/// Persists the cart as a small JSON string in SharedPreferences.
///
/// Storage is deliberately dumb: it knows how to read and write, nothing more.
/// All cart rules live in [CartController].
class CartStorage {
  static const String _key = 'kinship.cart.v1';

  Future<List<CartItem>> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <CartItem>[];

    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((dynamic e) =>
              CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (error) {
      // A stale or hand-edited payload must never crash the app: drop it and
      // start with an empty cart.
      debugPrint('CartStorage: discarding unreadable cart ($error)');
      await prefs.remove(_key);
      return <CartItem>[];
    }
  }

  Future<void> write(List<CartItem> items) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (items.isEmpty) {
      await prefs.remove(_key);
      return;
    }
    await prefs.setString(
      _key,
      jsonEncode(items.map((CartItem i) => i.toMap()).toList()),
    );
  }
}
