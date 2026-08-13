/// Which activity produced a passbook entry.
enum SessionMode {
  drill('Drill'),
  blitz('Blitz'),
  gameLab('Game Lab');

  const SessionMode(this.label);

  final String label;

  static SessionMode fromName(String name) => SessionMode.values.firstWhere(
        (mode) => mode.name == name,
        orElse: () => SessionMode.drill,
      );
}

/// An immutable record of one completed session.
class PassbookEntry {
  const PassbookEntry({
    required this.id,
    required this.recordedAt,
    required this.mode,
    required this.title,
    required this.total,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.score,
    required this.elapsed,
  });

  final String id;
  final DateTime recordedAt;
  final SessionMode mode;

  /// Human readable label — the section name, or the Game Lab mode name.
  final String title;

  final int total;
  final int correct;
  final int wrong;
  final int skipped;

  /// Net score after any negative marking. May be fractional.
  final double score;

  final Duration elapsed;

  /// Accuracy in the range 0..1, measured over attempted questions only.
  double get accuracy {
    final attempted = correct + wrong;
    return attempted == 0 ? 0 : correct / attempted;
  }

  int get accuracyPercent => (accuracy * 100).round();

  /// Average time spent per attempted question.
  Duration get pace {
    final attempted = correct + wrong;
    if (attempted == 0) return Duration.zero;
    return Duration(microseconds: elapsed.inMicroseconds ~/ attempted);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'recordedAt': recordedAt.millisecondsSinceEpoch,
        'mode': mode.name,
        'title': title,
        'total': total,
        'correct': correct,
        'wrong': wrong,
        'skipped': skipped,
        'score': score,
        'elapsedMs': elapsed.inMilliseconds,
      };

  factory PassbookEntry.fromJson(Map<String, dynamic> json) => PassbookEntry(
        id: json['id'] as String,
        recordedAt: DateTime.fromMillisecondsSinceEpoch(
          json['recordedAt'] as int,
        ),
        mode: SessionMode.fromName(json['mode'] as String),
        title: json['title'] as String,
        total: json['total'] as int,
        correct: json['correct'] as int,
        wrong: json['wrong'] as int,
        skipped: json['skipped'] as int,
        score: (json['score'] as num).toDouble(),
        elapsed: Duration(milliseconds: json['elapsedMs'] as int),
      );
}
