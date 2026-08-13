import 'package:aptitude_lab/models/passbook_entry.dart';
import 'package:aptitude_lab/services/ads/ads_service.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

PassbookEntry _entry(SessionMode mode) => PassbookEntry(
      id: '${mode.name}-${DateTime.now().microsecondsSinceEpoch}',
      recordedAt: DateTime.now(),
      mode: mode,
      title: 'Session',
      total: 10,
      correct: 6,
      wrong: 4,
      skipped: 0,
      score: 6,
      elapsed: const Duration(minutes: 1),
    );

void main() {
  group('isInterstitialDue', () {
    test('fires on every third round', () {
      final due = [
        for (var round = 0; round <= 9; round++)
          if (isInterstitialDue(round)) round,
      ];

      expect(due, [3, 6, 9]);
    });

    test('never fires before the first round', () {
      expect(isInterstitialDue(0), isFalse);
    });

    test('matches the documented cadence', () {
      expect(interstitialEveryRounds, 3);
    });
  });

  group('completedRounds', () {
    test('counts drills and blitz rounds', () {
      final state = AppState();

      state.recordSession(_entry(SessionMode.drill));
      state.recordSession(_entry(SessionMode.blitz));

      expect(state.completedRounds, 2);
    });

    test('ignores Game Lab runs', () {
      final state = AppState();

      state.recordSession(_entry(SessionMode.gameLab));
      state.recordSession(_entry(SessionMode.gameLab));

      expect(state.completedRounds, 0);
      expect(state.sessionsCompleted, 2);
    });

    test('drives an interstitial on the third exam-style round', () {
      final state = AppState();
      final shown = <int>[];

      for (var i = 0; i < 7; i++) {
        // Game Lab runs interleave without disturbing the cadence.
        state.recordSession(_entry(SessionMode.gameLab));
        state.recordSession(_entry(SessionMode.drill));
        if (isInterstitialDue(state.completedRounds)) {
          shown.add(state.completedRounds);
        }
      }

      expect(shown, [3, 6]);
    });

    test('resetProgress clears the counter', () {
      final state = AppState();
      state.recordSession(_entry(SessionMode.drill));

      state.resetProgress();

      expect(state.completedRounds, 0);
    });
  });

  group('NoOpAdsService', () {
    test('serves nothing and accepts every call', () {
      final ads = NoOpAdsService();

      expect(ads.enabled, isFalse);
      expect(() => ads.onRoundCompleted(3), returnsNormally);
      expect(ads.bannerSlot(), isNotNull);
    });
  });
}
