import 'app_config.dart';

/// Money rules in one place.
///
/// Both the cart preview and the placed order call into this, so the amount the
/// shopper sees on the cart screen is exactly the amount stored on the order.
abstract final class Pricing {
  static double deliveryFeeFor(double itemTotal) {
    if (itemTotal <= 0) return 0;
    return itemTotal >= AppConfig.freeDeliveryThreshold ? 0 : AppConfig.deliveryFee;
  }

  static double grandTotalFor(double itemTotal) =>
      itemTotal + deliveryFeeFor(itemTotal);

  /// How much more the shopper needs to add to unlock free delivery.
  static double amountToFreeDelivery(double itemTotal) {
    if (itemTotal <= 0) return AppConfig.freeDeliveryThreshold;
    final double remaining = AppConfig.freeDeliveryThreshold - itemTotal;
    return remaining < 0 ? 0 : remaining;
  }
}
