# Kinship — a simple e-commerce app in Flutter

Kinship is a small, complete shopping app: browse a catalogue, add things to a cart,
check out with Cash on Delivery or a simulated UPI payment, and follow the order from
*Placed* to *Delivered*.

It was built as a 48-hour assignment. The goal was not to cram in features — it was to
build the required five screens properly: clean UI, reusable widgets, real state
handling, and no dead ends.

| | |
|---|---|
| **Framework** | Flutter 3.24.5 · Dart 3.5.4 |
| **State** | `setState` + `ChangeNotifier` (no third-party state package) |
| **Local storage** | `shared_preferences` (JSON) |
| **Tests** | 14 passing · `flutter analyze` clean |
| **Platform** | Android (APK included) · also runs on web/desktop for quick checks |

<p align="center">
  <img src="screenshots/01-home.png" width="300" alt="Home screen" />
</p>

---

## Screens

| # | Screen | What it does |
|---|--------|--------------|
| 1 | **Home / Product listing** | 2-column grid of 10 products (image, name, price, MRP, discount, rating, Add to cart). Search + category filters. Live cart badge. |
| 2 | **Shopping cart** | Line items with quantity +/−, swipe-to-remove, undo, free-delivery progress, bill breakdown, total, Proceed to checkout. |
| 3 | **Checkout** | Delivery form with validation, order summary, bill, Cash on Delivery (mandatory) and UPI (simulated, with UPI ID validation). |
| 4 | **Order success** | Animated confirmation, generated Order ID (copyable), payment method, amount, address, status. |
| 5 | **My orders** | All orders with ID, items, total, payment method and status; tap for full details. |
| + | **Product detail** *(extra)* | Bigger image, description, ratings, quantity control. |
| + | **Order detail** *(extra)* | Status timeline, items, address, payment and bill. |

### Screenshots

<table>
<tr>
<td><img src="screenshots/01-home.png" width="240"><br><sub><b>1. Home</b> — grid, search, filters, cart badge</sub></td>
<td><img src="screenshots/03-product-detail.png" width="240"><br><sub><b>Product detail</b></sub></td>
<td><img src="screenshots/04-cart.png" width="240"><br><sub><b>2. Cart</b> — quantities, bill, total</sub></td>
</tr>
<tr>
<td><img src="screenshots/06-checkout-payment.png" width="240"><br><sub><b>3. Checkout</b> — COD selected</sub></td>
<td><img src="screenshots/07-checkout-upi.png" width="240"><br><sub><b>3. Checkout</b> — UPI selected</sub></td>
<td><img src="screenshots/08-order-success.png" width="240"><br><sub><b>4. Order success</b> — Order ID</sub></td>
</tr>
<tr>
<td><img src="screenshots/09-my-orders.png" width="240"><br><sub><b>5. My orders</b> — all three statuses</sub></td>
<td><img src="screenshots/10-order-detail.png" width="240"><br><sub><b>Order detail</b> — timeline + bill</sub></td>
<td><img src="screenshots/02-home-in-cart.png" width="240"><br><sub><b>Home</b> — cards switch to a stepper</sub></td>
</tr>
</table>

---

## How to run

You need Flutter installed (`flutter --version` should work). Everything else is in `pubspec.yaml`.

```bash
git clone <your-repo-url>
cd kinship
flutter pub get
flutter run                    # with a phone/emulator connected
```

Build a release APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

A ready-to-install APK is also included at **`release/kinship-v1.0.0.apk`**
(`adb install -r release/kinship-v1.0.0.apk`, or copy it to the phone and tap it —
you may need to allow "install from unknown sources").

Run the tests and the analyzer:

```bash
flutter test
flutter analyze
```

### VS Code

Open the folder, install the **Flutter** extension, pick a device in the status bar and press `F5`.
`launch.json` is not required.

---

## Project structure

```
lib/
├── main.dart                   # loads saved cart/orders, then runApp
├── app.dart                    # MaterialApp + theme
├── core/
│   ├── app_config.dart         # app name, delivery rules, timings
│   ├── pricing.dart            # delivery fee + totals (one source of truth)
│   ├── theme/app_colors.dart   # palette
│   ├── theme/app_theme.dart    # Material 3 theme, buttons, inputs
│   └── utils/                  # money formatting, form validators
├── data/
│   ├── models/                 # Product, CartItem, Order, OrderLine,
│   │                           #   DeliveryAddress, PaymentMethod, OrderStatus
│   ├── product_repository.dart # dummy catalogue + search
│   └── local/                  # cart_storage.dart, order_storage.dart
├── state/
│   ├── cart_controller.dart    # ChangeNotifier: items, quantities, totals
│   ├── order_controller.dart   # ChangeNotifier: place order, history
│   └── shell_controller.dart   # which bottom tab is active
├── screens/                    # home, product_detail, cart, checkout,
│                               #   order_success, my_orders, order_detail, main_shell
└── widgets/                    # product_card, quantity_stepper, cart_line_tile,
                                #   bill_details, payment_option_tile, order_card,
                                #   order_status_chip, empty_state, section_header,
                                #   cart_badge_button, category_chip
```

**Layering.** `screens` never compute money or write JSON. They read from `state/`,
which uses `data/` for models, the catalogue and storage, and `core/` for rules and
theme. Anything used on more than one screen lives in `widgets/`.

---

## How it works

### State management

I used **`setState` for screen-local UI state** and **two `ChangeNotifier` singletons
for shared data** (cart, orders) — with no state-management package.

```dart
final CartController cart = CartController.instance;   // app-wide truth
...
ListenableBuilder(                                     // rebuild only this subtree
  listenable: CartController.instance,
  builder: (context, _) => Text('${cart.itemCount}'),
);
```

Why this way?

* The assignment's shared state is small and unambiguous: a cart and a list of orders.
  A provider/riverpod layer would add a dependency and indirection without buying anything.
* `ListenableBuilder` is part of the framework, so the cart badge, product cards and
  totals rebuild *themselves* when a quantity changes — no prop-drilling, no
  `setState` calls cascading up the tree.
* Form state, the selected payment method, search text, filters and the "processing"
  overlay are local, so they stay in `setState` where they belong.

If this grew (auth, server sync, wishlist), the next step would be `Provider` or
`Riverpod` around exactly the same `CartController` — the controllers are already the
right shape.

### Data & persistence

* `CartController` holds `Map<productId, CartItem>` (insertion-ordered, so rows never
  reshuffle while tapping +/−).
* Only `{productId, quantity}` is written to storage; products are rehydrated from the
  catalogue. A price change can never leave stale prices in a saved cart.
* Orders store a **frozen copy** of each product (name, image, unit price), so order
  history never changes when the catalogue does.
* Storage keys: `kinship.cart.v1`, `kinship.orders.v1`. Unreadable JSON is discarded
  rather than crashing the app.

### Business rules (single source of truth: `core/pricing.dart`)

* Free delivery at or above **₹999**, otherwise **₹49**.
* Maximum **10 units** per line; the stepper disables `+` at the cap.
* Order ID: `KIN-YYMMDD-XXXX`, checked for collisions.
* Order status is **derived from age** rather than stored: under 10 min → *Placed*,
  under 45 min → *Processing*, after that → *Delivered*. It is a simulated warehouse;
  this keeps the demo alive without a backend.

---

## Demo data

So the app is never empty on a fresh install:

* **10 products** with bundled images (the app works fully offline — no network images).
* **Two past orders** are seeded on first launch, one *Processing* and one *Delivered*,
  so the Orders tab shows every status immediately.
* The checkout address is **pre-filled** ("Aarav Sharma", Vijayawada) so the flow can be
  reviewed in seconds. Every field is editable and validation is real.
* To start clean: clear app data, or uninstall/reinstall.

---

## Testing

`flutter test` runs 14 tests:

* `test/cart_controller_test.dart` — add/increment, decrement-to-remove, quantity cap,
  delivery-fee threshold, remove + undo restore, pricing consistency.
* `test/order_controller_test.dart` — placing an order freezes totals and empties the
  cart, small orders pay delivery, order IDs are unique, status advances with age,
  order survives a JSON round trip.
* `test/widget_test.dart` — home renders products with Add to cart; tapping one updates
  the cart and the badge.

---

## Limitations & what I'd do next

Honest list — these are deliberate scope cuts, not oversights:

1. **No backend.** Catalogue is static and orders live on the device only; a second
   device would not see them.
2. **UPI is simulated** — a delay plus a confirmation. No gateway, no money moves.
   A real build would use Razorpay/UPI intent behind the same `PaymentMethod` enum.
3. **No accounts.** One implicit user; the address is typed at checkout and not saved.
4. **Per-item selection in the cart** is not implemented — checkout takes the whole cart.
5. **No stock handling, coupons, wishlist, or product reviews.** Deliberately skipped to
   keep the code readable.
6. **Statuses advance by time**, not by real fulfilment events.
7. Only an **Android** APK is produced; the project builds for web too (it is how the
   screenshots were captured) but iOS was not built (no macOS here).

If I had another day: server-backed orders, saved addresses, and a proper payment
gateway drop-in — plus `flutter_driver`-based end-to-end tests.

---

## Credits

Product images are AI-generated for this project, so there are no stock-photo licences
to worry about. Icons are Material. Fonts are the platform defaults.

Built by **[your name]** · assignment for NextENT.
