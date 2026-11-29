/// Small, reusable form validators shared by the checkout form.
abstract final class Validators {
  static String? required(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? phone(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? pincode(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Pincode is required';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Enter a valid 6-digit pincode';
    return null;
  }

  static String? upiId(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your UPI ID to continue';
    if (!RegExp(r'^[\w.\-]{2,}@[a-zA-Z]{2,}$').hasMatch(v)) {
      return 'Looks invalid — try something like name@okhdfcbank';
    }
    return null;
  }
}
