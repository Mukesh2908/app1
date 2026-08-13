import 'dart:math';

import '../state/app_state.dart';

/// One row on the leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.accuracy,
    required this.sessions,
    required this.questions,
    this.isCurrentUser = false,
  });

  final String userId;
  final String displayName;

  /// Accuracy in the range 0..1.
  final double accuracy;

  final int sessions;
  final int questions;
  final bool isCurrentUser;

  int get accuracyPercent => (accuracy * 100).round();
}

/// A leaderboard page: the top slice plus where the current user sits.
class LeaderboardSnapshot {
  const LeaderboardSnapshot({
    required this.top,
    required this.currentUser,
    required this.currentUserRank,
    required this.totalPlayers,
    this.isLive = false,
  });

  final List<LeaderboardEntry> top;

  /// Null until the user has attempted at least one question.
  final LeaderboardEntry? currentUser;

  /// 1-based rank, or null when the user is unranked.
  final int? currentUserRank;

  final int totalPlayers;

  /// False while the board is filled with simulated players.
  final bool isLive;
}

/// Supplies leaderboard data to the UI.
abstract class LeaderboardService {
  Future<LeaderboardSnapshot> fetchTop({int limit = 20});

  /// Publishes the user's standing after a session has been filed.
  ///
  /// Implementations that hold no remote state may ignore this.
  Future<void> submitStanding();
}

/// Below this many lifetime questions a player is not ranked, so a single
/// lucky answer cannot top the board at 100%.
const int leaderboardMinQuestions = 10;

/// Local stand-in that mixes the real user into a stable cast of bots.
///
/// Keeps the leaderboard screen useful before a backend exists.
class SimulatedLeaderboardService implements LeaderboardService {
  const SimulatedLeaderboardService(this._state);

  final AppState _state;

  static const List<String> _names = [
    'Aarav', 'Diya', 'Rohan', 'Meera', 'Kabir', 'Ananya', 'Vikram', 'Sara',
    'Arjun', 'Ishita', 'Nikhil', 'Priya', 'Dev', 'Tara', 'Aditya', 'Neha',
    'Rahul', 'Kavya', 'Manav', 'Riya', 'Yash', 'Sneha', 'Karan', 'Pooja',
  ];

  @override
  Future<void> submitStanding() async {
    // Nothing to publish: this board is generated locally on every read.
  }

  @override
  Future<LeaderboardSnapshot> fetchTop({int limit = 20}) async {
    // A brief delay so the UI exercises its loading state.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    // A fixed seed keeps the bots stable between refreshes.
    final random = Random(20240817);
    final rows = <LeaderboardEntry>[
      for (var i = 0; i < _names.length; i++)
        LeaderboardEntry(
          userId: 'bot-$i',
          displayName: _names[i],
          accuracy: 0.52 + random.nextDouble() * 0.46,
          sessions: 3 + random.nextInt(40),
          questions: 30 + random.nextInt(600),
        ),
    ];

    LeaderboardEntry? me;
    if (_state.questionsAttempted >= leaderboardMinQuestions) {
      me = LeaderboardEntry(
        userId: 'me',
        displayName: 'You',
        accuracy: _state.lifetimeAccuracy,
        sessions: _state.sessionsCompleted,
        questions: _state.questionsAttempted,
        isCurrentUser: true,
      );
      rows.add(me);
    }

    rows.sort(_byScore);

    final rank = me == null ? null : rows.indexOf(me) + 1;
    return LeaderboardSnapshot(
      top: rows.take(limit).toList(),
      currentUser: me,
      currentUserRank: rank,
      totalPlayers: rows.length,
    );
  }

  /// Accuracy first, then volume as the tie-breaker.
  static int _byScore(LeaderboardEntry a, LeaderboardEntry b) {
    final byAccuracy = b.accuracy.compareTo(a.accuracy);
    if (byAccuracy != 0) return byAccuracy;
    return b.questions.compareTo(a.questions);
  }
}
