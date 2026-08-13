import 'package:flutter/material.dart';

import 'app.dart';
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
  final sounds = AudioPlayersSoundService(isEnabled: () => appState.soundEnabled);
  await sounds.warmUp();

  runApp(AptitudeLabApp(appState: appState, sounds: sounds));
}
