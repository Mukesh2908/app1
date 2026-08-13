import 'package:flutter/foundation.dart';

/// The one thing this app sells.
const String fullAccessProductId = 'unlock_full_access';

/// Talks to the platform store on behalf of the paywall.
///
/// Notifies listeners as availability, price, or an in-flight purchase change,
/// so the paywall can render its state without polling.
abstract class PurchaseService extends ChangeNotifier {
  /// False when the store cannot be reached, or on platforms without billing.
  bool get isAvailable;

  /// Localised price, e.g. "₹149". Null until the product has been fetched.
  String? get priceLabel;

  /// True while a purchase or restore is in flight.
  bool get isBusy;

  /// Message from the last failed attempt, cleared when a new one starts.
  String? get lastError;

  /// Starts the purchase flow. No-op when the product is not loaded.
  Future<void> buy();

  /// Re-applies a purchase made on another device or before a reinstall.
  Future<void> restore();

  @override
  void dispose();
}

/// Used where there is no billing support: web, and tests.
class UnavailablePurchaseService extends PurchaseService {
  UnavailablePurchaseService();

  @override
  bool get isAvailable => false;

  @override
  String? get priceLabel => null;

  @override
  bool get isBusy => false;

  @override
  String? get lastError => null;

  @override
  Future<void> buy() async {}

  @override
  Future<void> restore() async {}
}
