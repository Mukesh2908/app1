import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'purchase_service.dart';

/// Builds the billing service for Android and iOS; anything else reports the
/// store as unavailable.
Future<PurchaseService> createPurchaseService({
  required void Function() onUnlocked,
}) async {
  if (!Platform.isAndroid && !Platform.isIOS) {
    return UnavailablePurchaseService();
  }

  final service = StorePurchaseService(onUnlocked: onUnlocked);
  await service.initialize();
  return service;
}

/// Buys and restores the single non-consumable unlock through the platform
/// store.
class StorePurchaseService extends PurchaseService {
  StorePurchaseService({required this.onUnlocked});

  /// Called once a purchase or restore has been accepted.
  final void Function() onUnlocked;

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  ProductDetails? _product;
  bool _available = false;
  bool _busy = false;
  String? _error;

  @override
  bool get isAvailable => _available && _product != null;

  @override
  String? get priceLabel => _product?.price;

  @override
  bool get isBusy => _busy;

  @override
  String? get lastError => _error;

  /// Connects to the store and fetches the product.
  ///
  /// The purchase stream is subscribed before anything else so a purchase that
  /// completed while the app was closed is delivered rather than dropped.
  Future<void> initialize() async {
    _subscription = _iap.purchaseStream.listen(
      _onPurchasesUpdated,
      onError: (Object error) {
        _error = '$error';
        notifyListeners();
      },
    );

    try {
      _available = await _iap.isAvailable();
      if (!_available) {
        notifyListeners();
        return;
      }

      final response = await _iap.queryProductDetails({fullAccessProductId});
      if (response.productDetails.isNotEmpty) {
        _product = response.productDetails.first;
      } else {
        // Almost always a store-configuration problem rather than a bug.
        debugPrint(
          'PurchaseService: $fullAccessProductId not found '
          '(not found: ${response.notFoundIDs})',
        );
      }
    } catch (error) {
      _available = false;
      _error = '$error';
      debugPrint('PurchaseService: store unavailable ($error)');
    }

    notifyListeners();
  }

  @override
  Future<void> buy() async {
    final product = _product;
    if (product == null || _busy) return;

    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (error) {
      _busy = false;
      _error = '$error';
      notifyListeners();
    }
  }

  @override
  Future<void> restore() async {
    if (_busy) return;

    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await _iap.restorePurchases();
    } catch (error) {
      _error = '$error';
    }

    // A restore that finds nothing produces no stream event, so the busy flag
    // is cleared here rather than waiting for one.
    _busy = false;
    notifyListeners();
  }

  Future<void> _onPurchasesUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _busy = true;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _busy = false;
          if (purchase.productID == fullAccessProductId) {
            // A production build should verify the receipt server-side before
            // granting the entitlement; this trusts the local result.
            onUnlocked();
          }

        case PurchaseStatus.error:
          _busy = false;
          _error = purchase.error?.message ?? 'The purchase could not complete.';

        case PurchaseStatus.canceled:
          _busy = false;
      }

      // Required on both stores, including for failures, or the purchase is
      // redelivered on every launch.
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}
