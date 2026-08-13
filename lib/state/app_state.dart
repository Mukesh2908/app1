import '../models/passbook_entry.dart';
import '../models/weak_area_stat.dart';

/// Central, in-memory store for everything the user accumulates.
///
/// Accessed through [AppState.instance].
class AppState {
  AppState._();

  static final AppState instance = AppState._();

  final List<PassbookEntry> _passbookEntries = [];
  final Map<String, WeakAreaStat> _weakAreaStats = {};
  int _blitzHighScore = 0;
  bool _negMarking = false;

  /// Completed sessions, most recent first.
  List<PassbookEntry> get passbookEntries => List.unmodifiable(_passbookEntries);

  /// Per-topic accuracy, keyed by topic label.
  Map<String, WeakAreaStat> get weakAreaStats => Map.unmodifiable(_weakAreaStats);

  int get blitzHighScore => _blitzHighScore;

  /// When true, wrong answers cost a quarter mark, as in the real exam.
  bool get negMarking => _negMarking;

  set negMarking(bool value) {
    if (_negMarking == value) return;
    _negMarking = value;
  }

  /// Folds a single answered question into the topic statistics.
  void recordAttempt({required String topic, required bool wasCorrect}) {
    final existing = _weakAreaStats[topic] ?? WeakAreaStat(topic: topic);
    _weakAreaStats[topic] = existing.merge(wasCorrect: wasCorrect);
  }

  /// Files a finished session in the passbook.
  void recordSession(PassbookEntry entry) {
    _passbookEntries.insert(0, entry);
  }

  /// Keeps the best blitz score seen so far. Returns true on a new record.
  bool submitBlitzScore(int score) {
    if (score <= _blitzHighScore) return false;
    _blitzHighScore = score;
    return true;
  }

  void resetProgress() {
    _passbookEntries.clear();
    _weakAreaStats.clear();
    _blitzHighScore = 0;
  }

  // ------------------------------------------------------------- derived

  int get sessionsCompleted => _passbookEntries.length;

  /// Lifetime accuracy across every attempted question, in the range 0..1.
  double get lifetimeAccuracy {
    var attempted = 0;
    var correct = 0;
    for (final stat in _weakAreaStats.values) {
      attempted += stat.attempted;
      correct += stat.correct;
    }
    return attempted == 0 ? 0 : correct / attempted;
  }

  int get questionsAttempted =>
      _weakAreaStats.values.fold(0, (sum, stat) => sum + stat.attempted);

  /// Topics with enough evidence to be considered weak, worst first.
  List<WeakAreaStat> get weakTopics {
    final weak = _weakAreaStats.values.where((stat) => stat.isWeak).toList()
      ..sort((a, b) => a.accuracy.compareTo(b.accuracy));
    return weak;
  }

  /// All topic stats ordered from worst to best accuracy.
  List<WeakAreaStat> get rankedTopics {
    final ranked = _weakAreaStats.values.toList()
      ..sort((a, b) => a.accuracy.compareTo(b.accuracy));
    return ranked;
  }

  /// Number of consecutive days, ending today, with at least one session.
  int get dayStreak {
    if (_passbookEntries.isEmpty) return 0;

    final days = _passbookEntries
        .map((entry) => DateTime(
              entry.recordedAt.year,
              entry.recordedAt.month,
              entry.recordedAt.day,
            ))
        .toSet();

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);

    // A streak may legitimately start yesterday if today has no session yet.
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }

    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
