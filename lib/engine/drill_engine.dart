import 'dart:math';

import '../models/passbook_entry.dart';
import '../models/question.dart';
import '../services/sound_service.dart';

/// How a single question was answered.
enum AnswerOutcome { correct, wrong, skipped }

/// The outcome of one [DrillEngine.resolve] call.
class DrillResolution {
  const DrillResolution({
    required this.question,
    required this.outcome,
    required this.selectedIndex,
    required this.scoreDelta,
    required this.isFinished,
  });

  final Question question;
  final AnswerOutcome outcome;

  /// The option the user tapped, or null when the question was skipped.
  final int? selectedIndex;

  /// Marks gained or lost, already accounting for negative marking.
  final double scoreDelta;

  /// True when this was the final question of the drill.
  final bool isFinished;

  bool get wasCorrect => outcome == AnswerOutcome.correct;
  int get correctIndex => question.correctIndex;
}

/// Drives a fixed list of questions and keeps the running tally.
///
/// The engine is deliberately free of UI and storage concerns: it reports each
/// answered question through [onAttempt] and hands back a [PassbookEntry] via
/// [buildEntry] once the run is over.
class DrillEngine {
  DrillEngine({
    required List<Question> questions,
    required this.negMarking,
    this.onAttempt,
    this.sounds = const SilentSoundService(),
  }) : _questions = List.unmodifiable(questions) {
    _stopwatch.start();
  }

  /// Builds an engine over a shuffled subset of [pool].
  factory DrillEngine.shuffled({
    required List<Question> pool,
    required bool negMarking,
    int? limit,
    Random? random,
    void Function({required String topic, required bool wasCorrect})? onAttempt,
    SoundService sounds = const SilentSoundService(),
  }) {
    final shuffled = List<Question>.of(pool)..shuffle(random ?? Random());
    final take = limit == null ? shuffled.length : min(limit, shuffled.length);
    return DrillEngine(
      questions: shuffled.take(take).toList(),
      negMarking: negMarking,
      onAttempt: onAttempt,
      sounds: sounds,
    );
  }

  /// Marks deducted for a wrong answer when negative marking is on.
  static const double penalty = 0.25;

  final List<Question> _questions;
  final bool negMarking;

  /// Called once per answered question so callers can update topic stats.
  final void Function({required String topic, required bool wasCorrect})?
      onAttempt;

  /// Feedback cues played as each answer is graded.
  final SoundService sounds;

  final Stopwatch _stopwatch = Stopwatch();

  int _index = 0;
  int _correct = 0;
  int _wrong = 0;
  int _skipped = 0;
  double _score = 0;

  List<Question> get questions => _questions;
  int get total => _questions.length;
  int get index => _index;

  /// 1-based position shown in the UI.
  int get position => min(_index + 1, total);

  int get correct => _correct;
  int get wrong => _wrong;
  int get skipped => _skipped;
  double get score => _score;

  bool get isFinished => _index >= total;

  Duration get elapsed => _stopwatch.elapsed;

  /// The question awaiting an answer. Only valid while [isFinished] is false.
  Question get current => _questions[_index];

  /// Fraction of the drill completed, in the range 0..1.
  double get progress => total == 0 ? 1 : _index / total;

  /// Grades [selectedIndex] against the current question and advances.
  ///
  /// Pass null to skip. Skipped questions never incur a penalty.
  DrillResolution resolve(int? selectedIndex) {
    if (isFinished) {
      throw StateError('resolve() called after the drill finished');
    }

    final question = current;
    final AnswerOutcome outcome;
    double delta = 0;

    if (selectedIndex == null) {
      // A skip is a deliberate choice, so it passes without a cue.
      outcome = AnswerOutcome.skipped;
      _skipped++;
    } else if (question.isCorrect(selectedIndex)) {
      outcome = AnswerOutcome.correct;
      delta = 1;
      _correct++;
      sounds.correct();
    } else {
      outcome = AnswerOutcome.wrong;
      delta = negMarking ? -penalty : 0;
      _wrong++;
      sounds.wrong();
    }

    _score += delta;

    if (outcome != AnswerOutcome.skipped) {
      onAttempt?.call(
        topic: question.topic,
        wasCorrect: outcome == AnswerOutcome.correct,
      );
    }

    _index++;
    if (isFinished) _stopwatch.stop();

    return DrillResolution(
      question: question,
      outcome: outcome,
      selectedIndex: selectedIndex,
      scoreDelta: delta,
      isFinished: isFinished,
    );
  }

  /// Snapshots the run as a passbook entry.
  PassbookEntry buildEntry({
    required String title,
    SessionMode mode = SessionMode.drill,
  }) {
    return PassbookEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}',
      recordedAt: DateTime.now(),
      mode: mode,
      title: title,
      total: total,
      correct: _correct,
      wrong: _wrong,
      skipped: _skipped,
      score: _score,
      elapsed: _stopwatch.elapsed,
    );
  }
}
