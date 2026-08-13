import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/passbook_entry.dart';
import '../models/weak_area_stat.dart';

/// Reads and writes the durable slice of [AppState] through
/// `shared_preferences`.
///
/// Writes are fire-and-forget: `shared_preferences` updates its in-memory cache
/// synchronously and flushes to disk in the background, so callers never have to
/// await a save.
class AppStorage {
  AppStorage(this._prefs);

  static const String _keyPassbook = 'passbook_entries';
  static const String _keyWeakAreas = 'weak_area_stats';
  static const String _keyBlitzHighScore = 'blitz_high_score';
  static const String _keyNegMarking = 'neg_marking';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyCompletedRounds = 'completed_rounds';
  static const String _keyFullAccess = 'full_access_unlocked';

  final SharedPreferences _prefs;

  static Future<AppStorage> open() async =>
      AppStorage(await SharedPreferences.getInstance());

  // ------------------------------------------------------------- passbook

  /// Stored sessions, newest first. Rows that fail to parse are dropped rather
  /// than taking the whole history down with them.
  List<PassbookEntry> readPassbook() {
    final raw = _prefs.getStringList(_keyPassbook);
    if (raw == null) return [];

    final entries = <PassbookEntry>[];
    for (final row in raw) {
      final entry = _decode(row, PassbookEntry.fromJson);
      if (entry != null) entries.add(entry);
    }
    return entries;
  }

  void writePassbook(List<PassbookEntry> entries) {
    unawaited(
      _prefs.setStringList(
        _keyPassbook,
        entries.map((entry) => jsonEncode(entry.toJson())).toList(),
      ),
    );
  }

  // ------------------------------------------------------------ weak areas

  Map<String, WeakAreaStat> readWeakAreas() {
    final raw = _prefs.getStringList(_keyWeakAreas);
    if (raw == null) return {};

    final stats = <String, WeakAreaStat>{};
    for (final row in raw) {
      final stat = _decode(row, WeakAreaStat.fromJson);
      if (stat != null) stats[stat.topic] = stat;
    }
    return stats;
  }

  void writeWeakAreas(Map<String, WeakAreaStat> stats) {
    unawaited(
      _prefs.setStringList(
        _keyWeakAreas,
        stats.values.map((stat) => jsonEncode(stat.toJson())).toList(),
      ),
    );
  }

  // --------------------------------------------------------------- scalars

  int readBlitzHighScore() => _prefs.getInt(_keyBlitzHighScore) ?? 0;

  /// Lifetime count of drill and blitz rounds, used to pace interstitials.
  int readCompletedRounds() => _prefs.getInt(_keyCompletedRounds) ?? 0;

  void writeCompletedRounds(int rounds) {
    unawaited(_prefs.setInt(_keyCompletedRounds, rounds));
  }

  void writeBlitzHighScore(int score) {
    unawaited(_prefs.setInt(_keyBlitzHighScore, score));
  }

  bool readNegMarking() => _prefs.getBool(_keyNegMarking) ?? false;

  void writeNegMarking(bool enabled) {
    unawaited(_prefs.setBool(_keyNegMarking, enabled));
  }

  /// Sound is on unless the user has turned it off.
  bool readSoundEnabled() => _prefs.getBool(_keySoundEnabled) ?? true;

  void writeSoundEnabled(bool enabled) {
    unawaited(_prefs.setBool(_keySoundEnabled, enabled));
  }

  /// Cached entitlement. The store remains the source of truth; this only
  /// avoids a round trip on every launch.
  bool readFullAccess() => _prefs.getBool(_keyFullAccess) ?? false;

  void writeFullAccess(bool unlocked) {
    unawaited(_prefs.setBool(_keyFullAccess, unlocked));
  }

  /// Drops progress but leaves preferences and the entitlement alone.
  void clearProgress() {
    unawaited(_prefs.remove(_keyPassbook));
    unawaited(_prefs.remove(_keyWeakAreas));
    unawaited(_prefs.remove(_keyBlitzHighScore));
    unawaited(_prefs.remove(_keyCompletedRounds));
  }

  /// Decodes one stored row, returning null when it is unreadable.
  static T? _decode<T>(String row, T Function(Map<String, dynamic>) fromJson) {
    try {
      return fromJson(jsonDecode(row) as Map<String, dynamic>);
    } catch (error) {
      debugPrint('AppStorage: dropping unreadable row ($error)');
      return null;
    }
  }
}
