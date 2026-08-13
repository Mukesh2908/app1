import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../models/passbook_entry.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';

/// One prompt shown during a Game Lab round.
class ReflexRound {
  const ReflexRound({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.hint,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? hint;
}

/// The outcome of one [ReflexGameLogic.resolve] call.
class ReflexResolution {
  const ReflexResolution({
    required this.round,
    required this.selectedIndex,
    required this.wasCorrect,
    required this.timedOut,
    required this.scoreDelta,
    required this.streak,
    required this.isGameOver,
  });

  final ReflexRound round;

  /// The tapped option, or null when the round timed out.
  final int? selectedIndex;

  final bool wasCorrect;
  final bool timedOut;
  final int scoreDelta;
  final int streak;
  final bool isGameOver;
}

/// Shared machinery behind every Game Lab mode.
///
/// A mode supplies [gameTitle] and [buildRound]; the mixin owns scoring, the
/// streak, lives, the per-round countdown and the passbook hand-off, so all
/// modes behave identically.
mixin ReflexGameLogic<T extends StatefulWidget> on State<T> {
  // ------------------------------------------------------- mode contract

  /// Display name, also used as the passbook title.
  String get gameTitle;

  /// Produces the next prompt. [roundNumber] is 1-based and may be used to
  /// ramp up difficulty.
  ReflexRound buildRound(Random random, int roundNumber);

  /// Wall-clock budget for the whole run.
  Duration get sessionLength => const Duration(seconds: 60);

  /// Time allowed for a single round before it counts as a miss.
  Duration get roundLimit => const Duration(seconds: 5);

  /// Misses allowed before the run ends.
  int get startingLives => 3;

  // -------------------------------------------------------- shared state

  @protected
  final Random random = Random();

  static const Duration _tick = Duration(milliseconds: 100);

  ReflexRound? _round;
  Timer? _ticker;
  final Stopwatch _stopwatch = Stopwatch();

  /// Captured when a run starts so the passbook hand-off never has to reach for
  /// the context from inside a timer callback.
  AppState? _appState;

  /// Likewise for the feedback cues fired from [resolve].
  SoundService _sounds = const SilentSoundService();

  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _hits = 0;
  int _misses = 0;
  int _lives = 0;
  int _roundNumber = 0;
  int _sessionMillisLeft = 0;
  int _roundMillisLeft = 0;
  bool _isRunning = false;
  bool _isOver = false;
  ReflexResolution? _lastResolution;

  /// The prompt on screen. Null before the first [startGame].
  ReflexRound? get round => _round;

  int get score => _score;
  int get streak => _streak;
  int get bestStreak => _bestStreak;
  int get hits => _hits;
  int get misses => _misses;
  int get lives => _lives;
  int get roundNumber => _roundNumber;
  bool get isRunning => _isRunning;
  bool get isOver => _isOver;

  /// The most recent resolution, for flashing feedback in the UI.
  ReflexResolution? get lastResolution => _lastResolution;

  int get secondsLeft => (_sessionMillisLeft / 1000).ceil();

  /// Fraction of the current round's time still available, in the range 0..1.
  double get roundProgress {
    final limit = roundLimit.inMilliseconds;
    if (limit == 0) return 0;
    return (_roundMillisLeft / limit).clamp(0.0, 1.0);
  }

  /// Accuracy over answered rounds, in the range 0..1.
  double get accuracy {
    final attempted = _hits + _misses;
    return attempted == 0 ? 0 : _hits / attempted;
  }

  // ------------------------------------------------------------ controls

  /// Starts, or restarts, a run.
  void startGame() {
    _ticker?.cancel();
    _appState = context.read<AppState>();
    _sounds = context.read<SoundService>();
    setState(() {
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _hits = 0;
      _misses = 0;
      _lives = startingLives;
      _roundNumber = 0;
      _sessionMillisLeft = sessionLength.inMilliseconds;
      _isRunning = true;
      _isOver = false;
      _lastResolution = null;
      _nextRound();
    });

    _stopwatch
      ..reset()
      ..start();

    _ticker = Timer.periodic(_tick, (_) => _onTick());
  }

  /// Grades [selectedIndex] against the current round and advances.
  ///
  /// Pass null when the round timed out. Returns null if no round is active.
  ReflexResolution? resolve(int? selectedIndex) {
    final active = _round;
    if (!_isRunning || active == null) return null;

    final timedOut = selectedIndex == null;
    final wasCorrect = !timedOut && selectedIndex == active.correctIndex;

    var delta = 0;
    if (wasCorrect) {
      _hits++;
      _streak++;
      _bestStreak = max(_bestStreak, _streak);
      // A modest streak bonus rewards sustained accuracy without runaway scores.
      delta = 10 + min(_streak - 1, 5) * 2;
      _sounds.correct();
    } else {
      _misses++;
      _streak = 0;
      _lives--;
      _sounds.wrong();
    }
    _score = max(0, _score + delta);

    final isGameOver = _lives <= 0 || _sessionMillisLeft <= 0;

    final resolution = ReflexResolution(
      round: active,
      selectedIndex: selectedIndex,
      wasCorrect: wasCorrect,
      timedOut: timedOut,
      scoreDelta: delta,
      streak: _streak,
      isGameOver: isGameOver,
    );

    setState(() {
      _lastResolution = resolution;
      if (isGameOver) {
        _finish();
      } else {
        _nextRound();
      }
    });

    return resolution;
  }

  /// Ends the run early, e.g. when the user backs out.
  void stopGame() {
    if (!_isRunning) return;
    setState(_finish);
  }

  // ------------------------------------------------------------ internals

  void _nextRound() {
    _roundNumber++;
    _round = buildRound(random, _roundNumber);
    _roundMillisLeft = roundLimit.inMilliseconds;
  }

  void _onTick() {
    if (!mounted || !_isRunning) return;

    setState(() {
      _sessionMillisLeft -= _tick.inMilliseconds;
      _roundMillisLeft -= _tick.inMilliseconds;
    });

    if (_sessionMillisLeft <= 0) {
      setState(_finish);
    } else if (_roundMillisLeft <= 0) {
      resolve(null);
    }
  }

  void _finish() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch.stop();
    _isRunning = false;
    _isOver = true;

    _appState?.recordSession(
      PassbookEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(9999)}',
        recordedAt: DateTime.now(),
        mode: SessionMode.gameLab,
        title: gameTitle,
        total: _hits + _misses,
        correct: _hits,
        wrong: _misses,
        skipped: 0,
        score: _score.toDouble(),
        elapsed: _stopwatch.elapsed,
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }
}
