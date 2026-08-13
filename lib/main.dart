import 'package:flutter/material.dart';

import 'app.dart';
import 'services/ads/ads_platform.dart';
import 'services/ads/ads_service.dart';
import 'services/firestore_leaderboard_service.dart';
import 'services/leaderboard_service.dart';
import 'services/purchase/purchase_platform.dart';
import 'services/purchase/purchase_service.dart';
import 'services/sound_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore the passbook, topic stats and settings before the first frame so
  // the home screen opens with real numbers rather than zeroes.
  final appState = AppState();
  await appState.load();

  // The cues read the live preference, so the settings toggle takes effect
  // without any extra plumbing.
  final sounds = await SoundService.forPlatform(
    isEnabled: () => appState.soundEnabled,
  );

  // Ads resolve to a no-op on platforms without the SDK, so nothing below
  // needs a platform check.
  final AdsService ads = await createAdsService();

  // Billing resolves to an unavailable stub where there is no store.
  final PurchaseService purchases = await createPurchaseService(
    onUnlocked: () => appState.fullAccessUnlocked = true,
  );

  // Full access buys the ads away, so serving follows the entitlement.
  void syncAds() => ads.enabled = !appState.fullAccessUnlocked;
  syncAds();
  appState.addListener(syncAds);

  // Firestore when Firebase is configured, the practice board otherwise.
  final LeaderboardService leaderboard = await createLeaderboardService(
    appState,
  );

  runApp(
    AptitudeLabApp(
      appState: appState,
      sounds: sounds,
      ads: ads,
      purchases: purchases,
      leaderboard: leaderboard,
    ),
  );
}
