import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinship/app.dart';
import 'package:kinship/state/cart_controller.dart';
import 'package:kinship/state/order_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CartController.instance.resetForTest();
    await OrderController.instance.load();
  });

  testWidgets('home screen lists products with add-to-cart buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KinshipApp());
    await tester.pumpAndSettle();

    expect(find.text('Kinship'), findsOneWidget);
    expect(find.text('Aura Wireless Headphones'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add to cart'), findsWidgets);
    expect(find.text('Health check'), findsNothing);
  });

  testWidgets('adding a product updates the cart badge and total',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KinshipApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Add to cart').first);
    await tester.pump();

    expect(CartController.instance.itemCount, 1);

    // Cart tab badge should now show "1".
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.byIcon(Icons.shopping_bag_outlined).last);
    await tester.pumpAndSettle();

    expect(find.text('Proceed to checkout'), findsOneWidget);
  });
}
