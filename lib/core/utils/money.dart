import 'package:intl/intl.dart';

/// Indian Rupee formatting, e.g. 2499 -> ₹2,499
final NumberFormat _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String formatMoney(num amount) => _inr.format(amount);

/// Used by the free-delivery hint: "Add ₹120 more for free delivery".
String formatMoneyShort(num amount) =>
    NumberFormat.decimalPattern('en_IN').format(amount);
