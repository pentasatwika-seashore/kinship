import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_config.dart';
import '../core/pricing.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../core/utils/validators.dart';
import '../data/models/cart_item.dart';
import '../data/models/delivery_address.dart';
import '../data/models/order.dart';
import '../state/order_controller.dart';
import '../widgets/bill_details.dart';
import '../widgets/payment_option_tile.dart';
import '../widgets/section_header.dart';
import 'order_success_screen.dart';

/// Screen 3 — checkout and payment.
///
/// Takes an immutable snapshot of the cart so the summary cannot change
/// underneath the shopper while they are filling the form.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.items});

  final List<CartItem> items;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Pre-filled with demo values so the flow can be reviewed in seconds. Every
  // field stays editable and validation is real.
  late final TextEditingController _name =
      TextEditingController(text: 'Aarav Sharma');
  late final TextEditingController _phone =
      TextEditingController(text: '9876543210');
  late final TextEditingController _line1 =
      TextEditingController(text: '42, Lakeview Residency, MG Road');
  late final TextEditingController _city = TextEditingController(text: 'Vijayawada');
  late final TextEditingController _pincode = TextEditingController(text: '520010');
  final TextEditingController _upi = TextEditingController();

  PaymentMethod _method = PaymentMethod.cod;
  bool _processing = false;

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _name,
      _phone,
      _line1,
      _city,
      _pincode,
      _upi,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _itemTotal => widget.items.fold<double>(
        0,
        (double sum, CartItem item) => sum + item.lineTotal,
      );

  double get _deliveryFee => Pricing.deliveryFeeFor(_itemTotal);
  double get _total => _itemTotal + _deliveryFee;
  int get _itemCount =>
      widget.items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);

  DeliveryAddress get _address => DeliveryAddress(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        line1: _line1.text.trim(),
        city: _city.text.trim(),
        pincode: _pincode.text.trim(),
      );

  Future<void> _confirmOrder() async {
    if (_processing) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please check the highlighted fields')),
        );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _processing = true);

    try {
      // UPI is simulated: a short delay stands in for the payment gateway.
      if (_method == PaymentMethod.upi) {
        await Future<void>.delayed(AppConfig.upiSimulationDelay);
      }

      final Order order = await OrderController.instance.placeOrder(
        items: widget.items,
        paymentMethod: _method,
        address: _address,
        upiId: _method == PaymentMethod.upi ? _upi.text.trim() : null,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => OrderSuccessScreen(order: order),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _processing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not place the order: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stack(
        children: <Widget>[
          Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: <Widget>[
                const SectionHeader(
                  title: 'Delivery details',
                  trailing: Text(
                    'Pre-filled for demo',
                    style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                ),
                SurfaceCard(
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: (String? v) =>
                            Validators.required(v, label: 'Full name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Mobile number',
                          prefixText: '+91  ',
                        ),
                        validator: Validators.phone,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _line1,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        maxLines: 2,
                        minLines: 1,
                        decoration: const InputDecoration(
                          labelText: 'Address (house no, street, area)',
                        ),
                        validator: (String? v) =>
                            Validators.required(v, label: 'Address'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _city,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(labelText: 'City'),
                              validator: (String? v) =>
                                  Validators.required(v, label: 'City'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _pincode,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration:
                                  const InputDecoration(labelText: 'Pincode'),
                              validator: Validators.pincode,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(title: 'Order summary ($_itemCount items)'),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Column(
                    children: <Widget>[
                      for (final CartItem item in widget.items)
                        _SummaryLine(item: item),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                BillDetails(
                  itemTotal: _itemTotal,
                  deliveryFee: _deliveryFee,
                  total: _total,
                  itemCount: _itemCount,
                ),
                const SizedBox(height: 22),
                const SectionHeader(title: 'Payment method'),
                PaymentOptionTile(
                  method: PaymentMethod.cod,
                  selected: _method == PaymentMethod.cod,
                  badge: 'DEFAULT',
                  onTap: () => setState(() => _method = PaymentMethod.cod),
                ),
                const SizedBox(height: 10),
                PaymentOptionTile(
                  method: PaymentMethod.upi,
                  selected: _method == PaymentMethod.upi,
                  badge: 'SIMULATED',
                  onTap: () => setState(() => _method = PaymentMethod.upi),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: _method == PaymentMethod.upi
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                TextFormField(
                                  controller: _upi,
                                  keyboardType: TextInputType.emailAddress,
                                  autocorrect: false,
                                  decoration: const InputDecoration(
                                    labelText: 'UPI ID',
                                    hintText: 'yourname@okhdfcbank',
                                    prefixIcon: Icon(Icons.alternate_email_rounded,
                                        size: 19),
                                  ),
                                  validator: (String? v) =>
                                      _method == PaymentMethod.upi
                                          ? Validators.upiId(v)
                                          : null,
                                ),
                                const SizedBox(height: 10),
                                const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(Icons.info_outline_rounded,
                                        size: 14, color: AppColors.muted),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'This is a simulated payment for the '
                                        'demo — no money is charged and no UPI '
                                        'app is contacted.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          height: 1.4,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: 20),
                const _CashOnDeliveryNote(),
              ],
            ),
          ),
          if (_processing) _ProcessingOverlay(method: _method),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Text(
                    'Total payable',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const Spacer(),
                  Text(
                    formatMoney(_total),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _processing ? null : _confirmOrder,
                child: Text(
                  _method == PaymentMethod.cod
                      ? 'Place order'
                      : 'Pay ${formatMoney(_total)} via UPI',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset(
              item.product.imageAsset,
              height: 44,
              width: 44,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Qty ${item.quantity} · ${formatMoney(item.product.price)} each',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatMoney(item.lineTotal),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CashOnDeliveryNote extends StatelessWidget {
  const _CashOnDeliveryNote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.shield_outlined, size: 15, color: AppColors.muted),
        SizedBox(width: 7),
        Expanded(
          child: Text(
            'Cash on Delivery is always available. Your order is confirmed '
            'instantly and you pay when it arrives.',
            style: TextStyle(fontSize: 11.5, height: 1.45, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Blocks the UI while the (simulated) payment is in flight.
class _ProcessingOverlay extends StatelessWidget {
  const _ProcessingOverlay({required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const ModalBarrier(dismissible: false, color: Color(0x8A000000)),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.pine),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  method == PaymentMethod.cod
                      ? 'Placing your order…'
                      : 'Confirming UPI payment…',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  method == PaymentMethod.cod
                      ? 'This will only take a moment'
                      : 'Simulated · do not close the app',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
