import 'package:aptitude_lab/models/passbook_entry.dart';
import 'package:aptitude_lab/models/weak_area_stat.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:aptitude_lab/state/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

PassbookEntry _entry(String id) => PassbookEntry(
      id: id,
      recordedAt: DateTime.fromMillisecondsSinceEpoch(1723545600000),
      mode: SessionMode.blitz,
      title: 'Blitz round',
      total: 12,
      correct: 9,
      wrong: 3,
      skipped: 0,
      score: 8.25,
      elapsed: const Duration(seconds: 90),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('serialisation', () {
    test('PassbookEntry survives a round trip', () {
      final original = _entry('abc');

      final restored = PassbookEntry.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.recordedAt, original.recordedAt);
      expect(restored.mode, SessionMode.blitz);
      expect(restored.title, original.title);
      expect(restored.total, original.total);
      expect(restored.correct, original.correct);
      expect(restored.wrong, original.wrong);
      expect(restored.skipped, original.skipped);
      expect(restored.score, original.score);
      expect(restored.elapsed, original.elapsed);
    });

    test('WeakAreaStat survives a round trip', () {
      const original = WeakAreaStat(topic: 'Averages', attempted: 7, correct: 4);

      final restored = WeakAreaStat.fromJson(original.toJson());

      expect(restored.topic, 'Averages');
      expect(restored.attempted, 7);
      expect(restored.correct, 4);
    });

    test('an unknown mode falls back to drill', () {
      expect(SessionMode.fromName('nonsense'), SessionMode.drill);
    });
  });

  group('AppStorage', () {
    test('returns empty collections on a fresh install', () async {
      final storage = await AppStorage.open();

      expect(storage.readPassbook(), isEmpty);
      expect(storage.readWeakAreas(), isEmpty);
      expect(storage.readBlitzHighScore(), 0);
      expect(storage.readNegMarking(), isFalse);
    });

    test('reads back what it wrote', () async {
      final storage = await AppStorage.open();

      storage.writePassbook([_entry('one'), _entry('two')]);
      storage.writeWeakAreas({
        'Averages': const WeakAreaStat(
          topic: 'Averages',
          attempted: 3,
          correct: 1,
        ),
      });
      storage.writeBlitzHighScore(21);
      storage.writeNegMarking(true);

      expect(storage.readPassbook().map((e) => e.id), ['one', 'two']);
      expect(storage.readWeakAreas()['Averages']!.attempted, 3);
      expect(storage.readBlitzHighScore(), 21);
      expect(storage.readNegMarking(), isTrue);
    });

    test('drops unreadable rows instead of failing the whole read', () async {
      SharedPreferences.setMockInitialValues({
        'passbook_entries': ['not json at all'],
      });
      final storage = await AppStorage.open();

      expect(storage.readPassbook(), isEmpty);
    });

    test('clearProgress keeps preferences', () async {
      final storage = await AppStorage.open();
      storage.writeNegMarking(true);
      storage.writeBlitzHighScore(30);

      storage.clearProgress();

      expect(storage.readBlitzHighScore(), 0);
      expect(storage.readNegMarking(), isTrue);
    });
  });

  group('AppState persistence', () {
    test('survives a restart', () async {
      final state = AppState();
      await state.load();

      state.negMarking = true;
      state.recordAttempt(topic: 'Percentages', wasCorrect: true);
      state.recordAttempt(topic: 'Percentages', wasCorrect: false);
      state.recordSession(_entry('session-1'));
      state.submitBlitzScore(17);

      // A brand new instance stands in for the next app launch.
      final restarted = AppState();
      await restarted.load();

      expect(restarted.negMarking, isTrue);
      expect(restarted.blitzHighScore, 17);
      expect(restarted.passbookEntries.single.id, 'session-1');
      expect(restarted.weakAreaStats['Percentages']!.attempted, 2);
      expect(restarted.weakAreaStats['Percentages']!.correct, 1);
    });

    test('caps the passbook at the stored limit', () async {
      final state = AppState();
      await state.load();

      for (var i = 0; i <= AppState.passbookLimit + 5; i++) {
        state.recordSession(_entry('session-$i'));
      }

      expect(state.passbookEntries.length, AppState.passbookLimit);
      // Newest first, so the most recent session survives the trim.
      expect(
        state.passbookEntries.first.id,
        'session-${AppState.passbookLimit + 5}',
      );
    });

    test('resetProgress clears the stored passbook too', () async {
      final state = AppState();
      await state.load();
      state.recordSession(_entry('gone'));

      state.resetProgress();

      final restarted = AppState();
      await restarted.load();

      expect(restarted.passbookEntries, isEmpty);
      expect(restarted.blitzHighScore, 0);
    });
  });
}
