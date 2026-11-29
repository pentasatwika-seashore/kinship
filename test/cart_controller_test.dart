import 'package:flutter_test/flutter_test.dart';
import 'package:kinship/core/pricing.dart';
import 'package:kinship/data/product_repository.dart';
import 'package:kinship/state/cart_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final CartController cart = CartController.instance;
  final headphones = ProductRepository.byId('p-headphones')!; // ₹3,999
  final tshirt = ProductRepository.byId('p-tshirt')!; // ₹699

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    cart.resetForTest();
  });

  test('starts empty', () {
    expect(cart.isEmpty, isTrue);
    expect(cart.itemCount, 0);
    expect(cart.total, 0);
  });

  test('adding the same product increments instead of duplicating', () {
    cart.add(headphones);
    cart.add(headphones);

    expect(cart.lineCount, 1);
    expect(cart.itemCount, 2);
    expect(cart.subtotal, 7998);
  });

  test('decrementing a single-unit line removes it', () {
    cart.add(tshirt);
    cart.decrement(tshirt.id);

    expect(cart.isEmpty, isTrue);
    expect(cart.quantityOf(tshirt.id), 0);
  });

  test('quantity is clamped to the per-line maximum', () {
    for (int i = 0; i < 15; i++) {
      cart.add(tshirt);
    }
    expect(cart.quantityOf(tshirt.id), CartController.maxQuantityPerLine);
  });

  test('delivery fee is charged below the threshold and waived above it', () {
    cart.add(tshirt); // 699 → below 999
    expect(cart.deliveryFee, 49);
    expect(cart.total, 748);

    cart.add(headphones); // 4,698 total → free delivery
    expect(cart.deliveryFee, 0);
    expect(cart.total, cart.subtotal);
  });

  test('removing a line updates the total, undo restores the exact line', () {
    cart.add(tshirt, quantity: 3);
    final removed = cart.items.first;

    cart.remove(tshirt.id);
    expect(cart.subtotal, 0);

    cart.restore(removed);
    expect(cart.quantityOf(tshirt.id), 3);
    expect(cart.subtotal, 2097);
  });

  test('pricing helper matches the cart totals', () {
    cart.add(tshirt, quantity: 2);
    expect(Pricing.grandTotalFor(cart.subtotal), cart.total);
    expect(
      Pricing.amountToFreeDelivery(cart.subtotal),
      999 - 1398 < 0 ? 0 : 999 - 1398,
    );
  });
}
