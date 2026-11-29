import 'package:flutter/material.dart';

import 'app.dart';
import 'state/cart_controller.dart';
import 'state/order_controller.dart';

/// Loads persisted cart and orders *before* the first frame so the shopper never
/// sees an empty cart flash on a cold start. Both reads are local, so this adds
/// only a few milliseconds.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await CartController.instance.load();
    await OrderController.instance.load();
  } catch (error, stack) {
    // Persistence must never block the app from starting.
    debugPrint('Startup load failed: $error\n$stack');
  }

  runApp(const KinshipApp());
}
