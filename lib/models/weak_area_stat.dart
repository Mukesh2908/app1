/// Rolling accuracy tally for a single topic.
///
/// Instances are immutable; [merge] returns an updated copy so that callers can
/// treat the stats map as a value rather than mutating shared state.
class WeakAreaStat {
  const WeakAreaStat({
    required this.topic,
    this.attempted = 0,
    this.correct = 0,
  });

  final String topic;
  final int attempted;
  final int correct;

  int get wrong => attempted - correct;

  /// Accuracy in the range 0..1. Returns 0 when nothing has been attempted.
  double get accuracy => attempted == 0 ? 0 : correct / attempted;

  /// True once there is enough evidence to call this topic a genuine weakness.
  bool get isWeak => attempted >= 3 && accuracy < 0.6;

  WeakAreaStat merge({required bool wasCorrect}) => WeakAreaStat(
        topic: topic,
        attempted: attempted + 1,
        correct: correct + (wasCorrect ? 1 : 0),
      );

  Map<String, dynamic> toJson() => {
        'topic': topic,
        'attempted': attempted,
        'correct': correct,
      };

  factory WeakAreaStat.fromJson(Map<String, dynamic> json) => WeakAreaStat(
        topic: json['topic'] as String,
        attempted: json['attempted'] as int,
        correct: json['correct'] as int,
      );
}
