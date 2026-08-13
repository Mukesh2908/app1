import 'package:aptitude_lab/models/passbook_entry.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

PassbookEntry _entry({
  required String id,
  DateTime? recordedAt,
  int correct = 8,
  int wrong = 2,
}) {
  return PassbookEntry(
    id: id,
    recordedAt: recordedAt ?? DateTime.now(),
    mode: SessionMode.drill,
    title: 'Percentages',
    total: correct + wrong,
    correct: correct,
    wrong: wrong,
    skipped: 0,
    score: correct.toDouble(),
    elapsed: const Duration(minutes: 2),
  );
}

void main() {
  final state = AppState.instance;

  setUp(state.resetProgress);

  group('weak areas', () {
    test('accumulates attempts per topic', () {
      state.recordAttempt(topic: 'Averages', wasCorrect: true);
      state.recordAttempt(topic: 'Averages', wasCorrect: false);

      final stat = state.weakAreaStats['Averages']!;
      expect(stat.attempted, 2);
      expect(stat.correct, 1);
      expect(stat.accuracy, 0.5);
    });

    test('needs three attempts before calling a topic weak', () {
      state.recordAttempt(topic: 'Ratios', wasCorrect: false);
      state.recordAttempt(topic: 'Ratios', wasCorrect: false);
      expect(state.weakTopics, isEmpty);

      state.recordAttempt(topic: 'Ratios', wasCorrect: false);
      expect(state.weakTopics.single.topic, 'Ratios');
    });

    test('ranks topics worst first', () {
      state.recordAttempt(topic: 'Strong', wasCorrect: true);
      state.recordAttempt(topic: 'Weak', wasCorrect: false);

      expect(state.rankedTopics.first.topic, 'Weak');
    });

    test('lifetime accuracy spans every topic', () {
      state.recordAttempt(topic: 'A', wasCorrect: true);
      state.recordAttempt(topic: 'B', wasCorrect: true);
      state.recordAttempt(topic: 'B', wasCorrect: false);

      expect(state.questionsAttempted, 3);
      expect(state.lifetimeAccuracy, closeTo(2 / 3, 1e-9));
    });
  });

  group('blitz high score', () {
    test('keeps the best score and reports records', () {
      expect(state.submitBlitzScore(12), isTrue);
      expect(state.blitzHighScore, 12);

      expect(state.submitBlitzScore(9), isFalse);
      expect(state.blitzHighScore, 12);
    });
  });

  group('passbook', () {
    test('stores newest sessions first', () {
      state.recordSession(_entry(id: 'first'));
      state.recordSession(_entry(id: 'second'));

      expect(state.passbookEntries.first.id, 'second');
      expect(state.sessionsCompleted, 2);
    });
  });

  group('day streak', () {
    test('is zero without sessions', () {
      expect(state.dayStreak, 0);
    });

    test('counts consecutive days ending today', () {
      final now = DateTime.now();
      state.recordSession(_entry(id: 'a', recordedAt: now));
      state.recordSession(
        _entry(id: 'b', recordedAt: now.subtract(const Duration(days: 1))),
      );
      state.recordSession(
        _entry(id: 'c', recordedAt: now.subtract(const Duration(days: 2))),
      );

      expect(state.dayStreak, 3);
    });

    test('breaks when a day is missed', () {
      final now = DateTime.now();
      state.recordSession(_entry(id: 'a', recordedAt: now));
      state.recordSession(
        _entry(id: 'c', recordedAt: now.subtract(const Duration(days: 3))),
      );

      expect(state.dayStreak, 1);
    });

    test('still counts a streak that ended yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      state.recordSession(_entry(id: 'a', recordedAt: yesterday));

      expect(state.dayStreak, 1);
    });
  });
}
