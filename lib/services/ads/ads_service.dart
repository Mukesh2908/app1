import 'package:flutter/widgets.dart';

/// Advertising hooks used by the app.
///
/// The concrete implementation is chosen per platform by `ads_platform.dart`,
/// so screens never import the ad SDK directly and the web build stays clean.
abstract class AdsService {
  /// Widget for the home screen's banner slot.
  ///
  /// Returns a zero-height box when ads are unavailable or switched off, so the
  /// caller can drop it into a layout unconditionally.
  Widget bannerSlot();

  /// Called once a drill or blitz round has been filed.
  ///
  /// [roundsCompleted] is the running total of drill and blitz rounds, so the
  /// implementation can decide when an interstitial is due.
  void onRoundCompleted(int roundsCompleted);

  /// Stops serving ads, e.g. once full access has been purchased.
  set enabled(bool value);

  bool get enabled;

  Future<void> dispose();
}

/// Used on platforms without an ad SDK, and in tests.
class NoOpAdsService implements AdsService {
  NoOpAdsService();

  @override
  bool enabled = false;

  @override
  Widget bannerSlot() => const SizedBox.shrink();

  @override
  void onRoundCompleted(int roundsCompleted) {}

  @override
  Future<void> dispose() async {}
}

/// How many completed drill or blitz rounds separate two interstitials.
const int interstitialEveryRounds = 3;

/// True when [roundsCompleted] lands on an interstitial boundary.
bool isInterstitialDue(int roundsCompleted) =>
    roundsCompleted > 0 && roundsCompleted % interstitialEveryRounds == 0;
