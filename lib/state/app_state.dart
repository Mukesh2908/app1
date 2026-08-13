import 'package:flutter/foundation.dart';

import '../data/content.dart';
import '../models/passbook_entry.dart';
import '../models/weak_area_stat.dart';
import 'app_storage.dart';

/// Central store for everything the user accumulates.
///
/// Provided to the widget tree as a `ChangeNotifierProvider`; read it with
/// `context.watch<AppState>()` to rebuild on change, or `context.read<AppState>()`
/// to fire an action. Call [load] once at startup to restore the previous
/// session; after that every mutation writes straight back to disk, so callers
/// never have to think about persistence.
class AppState extends ChangeNotifier {
  /// Sessions kept on disk. Older entries fall off the end of the passbook.
  static const int passbookLimit = 200;

  final List<PassbookEntry> _passbookEntries = [];
  final Map<String, WeakAreaStat> _weakAreaStats = {};
  int _blitzHighScore = 0;
  int _completedRounds = 0;
  bool _negMarking = false;
  bool _soundEnabled = true;
  bool _fullAccessUnlocked = false;

  /// Null until [load] runs, which makes persistence a no-op in unit tests.
  AppStorage? _storage;

  /// Restores saved progress. Safe to call more than once.
  Future<void> load() async {
    final storage = await AppStorage.open();
    _storage = storage;

    _passbookEntries
      ..clear()
      ..addAll(storage.readPassbook());
    _weakAreaStats
      ..clear()
      ..addAll(storage.readWeakAreas());
    _blitzHighScore = storage.readBlitzHighScore();
    _completedRounds = storage.readCompletedRounds();
    _negMarking = storage.readNegMarking();
    _soundEnabled = storage.readSoundEnabled();
    _fullAccessUnlocked = storage.readFullAccess();

    notifyListeners();
  }

  /// Completed sessions, most recent first.
  List<PassbookEntry> get passbookEntries => List.unmodifiable(_passbookEntries);

  /// Per-topic accuracy, keyed by topic label.
  Map<String, WeakAreaStat> get weakAreaStats => Map.unmodifiable(_weakAreaStats);

  int get blitzHighScore => _blitzHighScore;

  /// Lifetime count of completed drill and blitz rounds. Game Lab runs do not
  /// count, so the interstitial cadence follows the exam-style modes only.
  int get completedRounds => _completedRounds;

  /// When true, wrong answers cost a quarter mark, as in the real exam.
  bool get negMarking => _negMarking;

  set negMarking(bool value) {
    if (_negMarking == value) return;
    _negMarking = value;
    _storage?.writeNegMarking(value);
    notifyListeners();
  }

  /// When false the drill and Game Lab feedback cues stay silent.
  bool get soundEnabled => _soundEnabled;

  set soundEnabled(bool value) {
    if (_soundEnabled == value) return;
    _soundEnabled = value;
    _storage?.writeSoundEnabled(value);
    notifyListeners();
  }

  /// True once the full-access product has been bought or restored.
  bool get fullAccessUnlocked => _fullAccessUnlocked;

  set fullAccessUnlocked(bool value) {
    if (_fullAccessUnlocked == value) return;
    _fullAccessUnlocked = value;
    _storage?.writeFullAccess(value);
    notifyListeners();
  }

  /// The first few sections are always open; the rest need full access.
  bool isSectionUnlocked(int index) =>
      _fullAccessUnlocked || index < Content.freeSectionCount;

  /// Game Lab is a full-access feature.
  bool get gameLabUnlocked => _fullAccessUnlocked;

  /// Folds a single answered question into the topic statistics.
  void recordAttempt({required String topic, required bool wasCorrect}) {
    final existing = _weakAreaStats[topic] ?? WeakAreaStat(topic: topic);
    _weakAreaStats[topic] = existing.merge(wasCorrect: wasCorrect);
    _storage?.writeWeakAreas(_weakAreaStats);
    notifyListeners();
  }

  /// Files a finished session in the passbook.
  void recordSession(PassbookEntry entry) {
    _passbookEntries.insert(0, entry);
    if (entry.mode != SessionMode.gameLab) {
      _completedRounds++;
      _storage?.writeCompletedRounds(_completedRounds);
    }
    if (_passbookEntries.length > passbookLimit) {
      _passbookEntries.removeRange(passbookLimit, _passbookEntries.length);
    }
    _storage?.writePassbook(_passbookEntries);
    notifyListeners();
  }

  /// Keeps the best blitz score seen so far. Returns true on a new record.
  bool submitBlitzScore(int score) {
    if (score <= _blitzHighScore) return false;
    _blitzHighScore = score;
    _storage?.writeBlitzHighScore(score);
    notifyListeners();
    return true;
  }

  void resetProgress() {
    _passbookEntries.clear();
    _weakAreaStats.clear();
    _blitzHighScore = 0;
    _completedRounds = 0;
    _storage?.clearProgress();
    notifyListeners();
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
