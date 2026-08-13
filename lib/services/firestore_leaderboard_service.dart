import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../state/app_state.dart';
import 'leaderboard_service.dart';

/// Brings up Firebase and returns the best leaderboard available.
///
/// Falls back to the simulated board when Firebase is not configured, so the
/// Ranks tab still works on a checkout without `google-services.json`,
/// `GoogleService-Info.plist`, or generated web options.
///
/// To go live, run `flutterfire configure` in the project root. On Android and
/// iOS that drops the platform config files in place and this code picks them
/// up unchanged; for web, pass the generated `DefaultFirebaseOptions` to
/// [Firebase.initializeApp] below.
Future<LeaderboardService> createLeaderboardService(AppState state) async {
  try {
    await Firebase.initializeApp();
    final service = FirestoreLeaderboardService(state);
    await service.signIn();
    return service;
  } catch (error) {
    debugPrint('Leaderboard: Firebase unavailable, using the practice board '
        '($error)');
    return SimulatedLeaderboardService(state);
  }
}

/// A real leaderboard backed by Firestore, with anonymous sign-in.
///
/// Each player owns one document keyed by their Firebase uid, holding their
/// lifetime standing rather than a row per session; ranking reads that
/// collection directly.
class FirestoreLeaderboardService implements LeaderboardService {
  FirestoreLeaderboardService(this._state);

  static const String collectionName = 'leaderboard';

  final AppState _state;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _uid;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(collectionName);

  /// Signs in anonymously, which is enough to own a leaderboard row.
  Future<void> signIn() async {
    _uid = _auth.currentUser?.uid ??
        (await _auth.signInAnonymously()).user?.uid;
  }

  /// A stable, readable handle derived from the uid, since anonymous accounts
  /// carry no display name.
  static String handleFor(String uid) {
    final tail = uid.length <= 4 ? uid : uid.substring(uid.length - 4);
    return 'Player ${tail.toUpperCase()}';
  }

  @override
  Future<void> submitStanding() async {
    final uid = _uid;
    if (uid == null) return;

    // Below the threshold there is nothing worth ranking yet.
    if (_state.questionsAttempted < leaderboardMinQuestions) return;

    try {
      await _collection.doc(uid).set({
        'displayName': handleFor(uid),
        'accuracy': _state.lifetimeAccuracy,
        'questions': _state.questionsAttempted,
        'sessions': _state.sessionsCompleted,
        'blitzHighScore': _state.blitzHighScore,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      // A failed publish must never interrupt a finished drill.
      debugPrint('Leaderboard: could not publish standing ($error)');
    }
  }

  @override
  Future<LeaderboardSnapshot> fetchTop({int limit = 20}) async {
    final uid = _uid;

    final topDocs = await _collection
        .orderBy('accuracy', descending: true)
        .orderBy('questions', descending: true)
        .limit(limit)
        .get();

    final top = [
      for (final doc in topDocs.docs) _entryFrom(doc.id, doc.data(), uid),
    ];

    final totalPlayers = await _countMatching(_collection);

    // The user may sit outside the top slice, so their row and rank are read
    // separately rather than being looked up in the page above.
    LeaderboardEntry? me;
    int? rank;
    if (uid != null) {
      final mine = await _collection.doc(uid).get();
      final data = mine.data();
      if (data != null) {
        me = _entryFrom(uid, data, uid);
        final accuracy = (data['accuracy'] as num?)?.toDouble() ?? 0;
        // Rank is one more than the number of players strictly ahead.
        final ahead = await _countMatching(
          _collection.where('accuracy', isGreaterThan: accuracy),
        );
        rank = ahead + 1;
      }
    }

    return LeaderboardSnapshot(
      top: top,
      currentUser: me,
      currentUserRank: rank,
      totalPlayers: totalPlayers,
      isLive: true,
    );
  }

  Future<int> _countMatching(Query<Map<String, dynamic>> query) async {
    final result = await query.count().get();
    return result.count ?? 0;
  }

  LeaderboardEntry _entryFrom(
    String id,
    Map<String, dynamic> data,
    String? currentUid,
  ) {
    final isMe = id == currentUid;
    return LeaderboardEntry(
      userId: id,
      displayName: isMe ? 'You' : (data['displayName'] as String? ?? 'Player'),
      accuracy: (data['accuracy'] as num?)?.toDouble() ?? 0,
      sessions: (data['sessions'] as num?)?.toInt() ?? 0,
      questions: (data['questions'] as num?)?.toInt() ?? 0,
      isCurrentUser: isMe,
    );
  }
}
