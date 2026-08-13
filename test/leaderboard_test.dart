import 'package:aptitude_lab/services/firestore_leaderboard_service.dart';
import 'package:aptitude_lab/services/leaderboard_service.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void _answer(AppState state, {required int correct, required int wrong}) {
  for (var i = 0; i < correct; i++) {
    state.recordAttempt(topic: 'Percentages', wasCorrect: true);
  }
  for (var i = 0; i < wrong; i++) {
    state.recordAttempt(topic: 'Percentages', wasCorrect: false);
  }
}

void main() {
  group('SimulatedLeaderboardService', () {
    test('leaves an unranked player off the board', () async {
      final state = AppState();
      _answer(state, correct: 3, wrong: 1);

      final snapshot = await SimulatedLeaderboardService(state).fetchTop();

      expect(state.questionsAttempted, lessThan(leaderboardMinQuestions));
      expect(snapshot.currentUser, isNull);
      expect(snapshot.currentUserRank, isNull);
      expect(snapshot.top.any((e) => e.isCurrentUser), isFalse);
    });

    test('ranks a player once they clear the threshold', () async {
      final state = AppState();
      _answer(state, correct: 20, wrong: 0);

      final snapshot = await SimulatedLeaderboardService(state).fetchTop();

      expect(snapshot.currentUser, isNotNull);
      expect(snapshot.currentUser!.accuracy, 1.0);
      expect(snapshot.currentUser!.questions, 20);
      // A perfect score should lead the board.
      expect(snapshot.currentUserRank, 1);
      expect(snapshot.top.first.isCurrentUser, isTrue);
    });

    test('places a weak player below the bots', () async {
      final state = AppState();
      _answer(state, correct: 2, wrong: 18);

      final snapshot = await SimulatedLeaderboardService(state).fetchTop();

      expect(snapshot.currentUserRank, snapshot.totalPlayers);
    });

    test('returns rows in descending accuracy order', () async {
      final snapshot = await SimulatedLeaderboardService(AppState()).fetchTop();

      for (var i = 1; i < snapshot.top.length; i++) {
        expect(
          snapshot.top[i - 1].accuracy,
          greaterThanOrEqualTo(snapshot.top[i].accuracy),
        );
      }
    });

    test('honours the requested page size', () async {
      final snapshot =
          await SimulatedLeaderboardService(AppState()).fetchTop(limit: 5);

      expect(snapshot.top.length, 5);
      expect(snapshot.totalPlayers, greaterThan(5));
    });

    test('is marked as not live', () async {
      final snapshot = await SimulatedLeaderboardService(AppState()).fetchTop();

      expect(snapshot.isLive, isFalse);
    });

    test('publishing a standing is a no-op', () async {
      await expectLater(
        SimulatedLeaderboardService(AppState()).submitStanding(),
        completes,
      );
    });
  });

  group('FirestoreLeaderboardService.handleFor', () {
    test('builds a stable handle from the tail of the uid', () {
      expect(
        FirestoreLeaderboardService.handleFor('abcdef4f2a'),
        'Player 4F2A',
      );
    });

    test('copes with a short uid', () {
      expect(FirestoreLeaderboardService.handleFor('ab'), 'Player AB');
    });

    test('is deterministic', () {
      const uid = 'zZ9q1x';
      expect(
        FirestoreLeaderboardService.handleFor(uid),
        FirestoreLeaderboardService.handleFor(uid),
      );
    });
  });
}
