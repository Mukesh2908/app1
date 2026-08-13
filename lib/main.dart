import 'package:flutter/material.dart';

import 'app.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore the passbook, topic stats and settings before the first frame so
  // the home screen opens with real numbers rather than zeroes.
  final appState = AppState();
  await appState.load();

  runApp(AptitudeLabApp(appState: appState));
}
