import 'purchase_service.dart';

/// Platforms without billing get a service that reports the store as absent.
Future<PurchaseService> createPurchaseService({
  required void Function() onUnlocked,
}) async =>
    UnavailablePurchaseService();
