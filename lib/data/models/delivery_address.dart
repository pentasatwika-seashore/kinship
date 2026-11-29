import 'package:flutter/foundation.dart';

/// Where the order ships. Kept intentionally small — the assignment does not
/// need address management, just enough to make checkout feel complete.
@immutable
class DeliveryAddress {
  const DeliveryAddress({
    required this.fullName,
    required this.phone,
    required this.line1,
    required this.city,
    required this.pincode,
  });

  final String fullName;
  final String phone;
  final String line1;
  final String city;
  final String pincode;

  String get singleLine => '$line1, $city - $pincode';

  Map<String, dynamic> toMap() => <String, dynamic>{
        'fullName': fullName,
        'phone': phone,
        'line1': line1,
        'city': city,
        'pincode': pincode,
      };

  factory DeliveryAddress.fromMap(Map<String, dynamic> map) => DeliveryAddress(
        fullName: map['fullName'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        line1: map['line1'] as String? ?? '',
        city: map['city'] as String? ?? '',
        pincode: map['pincode'] as String? ?? '',
      );
}
