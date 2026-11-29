import 'package:flutter_test/flutter_test.dart';
import 'package:kinship/data/models/cart_item.dart';
import 'package:kinship/data/models/delivery_address.dart';
import 'package:kinship/data/models/order.dart';
import 'package:kinship/data/product_repository.dart';
import 'package:kinship/state/cart_controller.dart';
import 'package:kinship/state/order_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final OrderController orders = OrderController.instance;
  final CartController cart = CartController.instance;
  const DeliveryAddress address = DeliveryAddress(
    fullName: 'Test User',
    phone: '9876543210',
    line1: '1 Test Street',
    city: 'Vijayawada',
    pincode: '520010',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    cart.resetForTest();
    await orders.resetForTest();
  });

  test('placing an order freezes totals, clears the cart and returns an id', () async {
    cart.add(ProductRepository.byId('p-tshirt')!, quantity: 2); // 1,398
    final List<CartItem> snapshot = cart.items.toList();

    final Order order = await orders.placeOrder(
      items: snapshot,
      paymentMethod: PaymentMethod.cod,
      address: address,
    );

    expect(order.id, startsWith('KIN-'));
    expect(order.itemTotal, 1398);
    expect(order.deliveryFee, 0, reason: 'above the free-delivery threshold');
    expect(order.total, 1398);
    expect(order.paymentMethod, PaymentMethod.cod);
    expect(cart.isEmpty, isTrue, reason: 'cart is emptied after checkout');
    expect(orders.orders.first.id, order.id);
  });

  test('delivery fee is applied to small orders', () async {
    cart.add(ProductRepository.byId('p-mug')!); // 899
    final Order order = await orders.placeOrder(
      items: cart.items.toList(),
      paymentMethod: PaymentMethod.upi,
      address: address,
      upiId: 'test@okhdfcbank',
    );

    expect(order.deliveryFee, 49);
    expect(order.total, 948);
    expect(order.upiId, 'test@okhdfcbank');
  });

  test('order ids are unique', () async {
    final Set<String> ids = <String>{};
    for (int i = 0; i < 5; i++) {
      final Order order = await orders.placeOrder(
        items: <CartItem>[
          CartItem(product: ProductRepository.byId('p-mug')!, quantity: 1),
        ],
        paymentMethod: PaymentMethod.cod,
        address: address,
      );
      ids.add(order.id);
    }
    expect(ids.length, 5);
  });

  test('status advances with the age of the order', () {
    final Order order = Order(
      id: 'KIN-TEST-0001',
      placedAt: DateTime(2026, 11, 28, 10),
      lines: const <OrderLine>[],
      itemTotal: 100,
      deliveryFee: 0,
      total: 100,
      paymentMethod: PaymentMethod.cod,
      address: address,
    );

    expect(
      order.statusAt(DateTime(2026, 11, 28, 10, 2)),
      OrderStatus.placed,
    );
    expect(
      order.statusAt(DateTime(2026, 11, 28, 10, 20)),
      OrderStatus.processing,
    );
    expect(
      order.statusAt(DateTime(2026, 11, 28, 12)),
      OrderStatus.delivered,
    );
  });

  test('order survives a JSON round trip', () {
    final Order order = Order(
      id: 'KIN-TEST-0002',
      placedAt: DateTime(2026, 11, 28, 9, 30),
      lines: const <OrderLine>[
        OrderLine(
          productId: 'p-mug',
          name: 'Sage Ceramic Mug Set',
          imageAsset: 'assets/images/mug.jpg',
          unitPrice: 899,
          quantity: 2,
        ),
      ],
      itemTotal: 1798,
      deliveryFee: 0,
      total: 1798,
      paymentMethod: PaymentMethod.upi,
      address: address,
      upiId: 'user@okaxis',
    );

    final Order copy = Order.fromMap(order.toMap());

    expect(copy.id, order.id);
    expect(copy.total, order.total);
    expect(copy.paymentMethod, PaymentMethod.upi);
    expect(copy.upiId, 'user@okaxis');
    expect(copy.lines.single.name, 'Sage Ceramic Mug Set');
    expect(copy.address.pincode, '520010');
  });
}
