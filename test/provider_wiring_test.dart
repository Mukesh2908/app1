import 'package:aptitude_lab/models/passbook_entry.dart';
import 'package:aptitude_lab/screens/home_screen.dart';
import 'package:aptitude_lab/screens/progress_screen.dart';
import 'package:aptitude_lab/screens/settings_screen.dart';
import 'package:aptitude_lab/services/ads/ads_service.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

PassbookEntry _entry() => PassbookEntry(
      id: 'session-1',
      recordedAt: DateTime.now(),
      mode: SessionMode.drill,
      title: 'Percentages',
      total: 10,
      correct: 7,
      wrong: 3,
      skipped: 0,
      score: 7,
      elapsed: const Duration(minutes: 3),
    );

Widget _wrap(AppState state, Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>.value(value: state),
      Provider<AdsService>.value(value: NoOpAdsService()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('home rebuilds when a session is filed', (tester) async {
    // Tall enough that the recent-sessions list is built rather than being
    // left off-screen by the ListView.
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = AppState();
    await tester.pumpWidget(_wrap(state, const HomeScreen()));

    expect(find.text('Start a streak today'), findsOneWidget);
    expect(find.text('Percentages'), findsNothing);

    // No setState anywhere: the notifier alone drives the rebuild.
    state.recordSession(_entry());
    await tester.pump();

    expect(find.text('1 day in a row'), findsOneWidget);
    expect(find.text('Percentages'), findsOneWidget);
  });

  testWidgets('passbook rebuilds when a session is filed', (tester) async {
    final state = AppState();
    await tester.pumpWidget(_wrap(state, const Scaffold(body: PassbookTab())));

    expect(find.text('No sessions yet'), findsOneWidget);

    state.recordSession(_entry());
    await tester.pump();

    expect(find.text('No sessions yet'), findsNothing);
    expect(find.text('70%'), findsOneWidget);
  });

  testWidgets('weak areas rebuild as attempts land', (tester) async {
    final state = AppState();
    await tester.pumpWidget(_wrap(state, const Scaffold(body: WeakAreasTab())));

    expect(find.text('Nothing measured yet'), findsOneWidget);

    state.recordAttempt(topic: 'Averages', wasCorrect: false);
    await tester.pump();

    expect(find.text('Averages'), findsOneWidget);
    expect(find.text('0 of 1 correct'), findsOneWidget);
  });

  testWidgets('settings toggles write through to the state', (tester) async {
    final state = AppState();
    await tester.pumpWidget(_wrap(state, const SettingsScreen()));

    final negMarking =
        find.widgetWithText(SwitchListTile, 'Negative marking');
    final sound = find.widgetWithText(SwitchListTile, 'Answer sounds');

    expect(state.negMarking, isFalse);
    expect(state.soundEnabled, isTrue);

    await tester.tap(negMarking);
    await tester.tap(sound);
    await tester.pump();

    expect(state.negMarking, isTrue);
    expect(state.soundEnabled, isFalse);
    expect(tester.widget<SwitchListTile>(negMarking).value, isTrue);
    expect(tester.widget<SwitchListTile>(sound).value, isFalse);
  });

  testWidgets('settings records track the state', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = AppState();
    await tester.pumpWidget(_wrap(state, const SettingsScreen()));

    state.submitBlitzScore(14);
    await tester.pump();

    expect(find.text('14'), findsOneWidget);
  });
}
