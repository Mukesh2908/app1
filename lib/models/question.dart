/// A single multiple-choice question in the practice bank.
class Question {
  const Question({
    required this.id,
    required this.sectionId,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final String id;

  /// Id of the [Section] this question belongs to.
  final String sectionId;

  /// Fine-grained skill label used to build weak-area statistics.
  final String topic;

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  String get correctOption => options[correctIndex];

  bool isCorrect(int? selectedIndex) => selectedIndex == correctIndex;
}
