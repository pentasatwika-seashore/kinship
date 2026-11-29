/// App-wide constants that are referenced from more than one feature.
///
/// Keeping these in one place means the delivery rules can be changed without
/// hunting through the UI layer.
abstract final class AppConfig {
  static const String appName = 'Kinship';
  static const String tagline = 'Everyday essentials, thoughtfully picked.';

  /// Orders of this value or more ship for free.
  static const double freeDeliveryThreshold = 999;

  /// Flat delivery charge applied below [freeDeliveryThreshold].
  static const double deliveryFee = 49;

  /// Simulated UPI settlement delay. Used only to make the demo feel real.
  static const Duration upiSimulationDelay = Duration(milliseconds: 1600);

  /// How long a freshly placed order stays in each status.
  static const Duration processingAfter = Duration(minutes: 10);
  static const Duration deliveredAfter = Duration(minutes: 45);
}
