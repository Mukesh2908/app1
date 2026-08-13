import 'package:flutter/material.dart';

import 'app.dart';
import 'services/ads/ads_platform.dart';
import 'services/ads/ads_service.dart';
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

  runApp(AptitudeLabApp(appState: appState, sounds: sounds, ads: ads));
}
