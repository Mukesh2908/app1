import 'package:aptitude_lab/engine/drill_engine.dart';
import 'package:aptitude_lab/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

const _questions = [
  Question(
    id: 'q1',
    sectionId: 's',
    topic: 'Topic A',
    prompt: '2 + 2',
    options: ['3', '4'],
    correctIndex: 1,
  ),
  Question(
    id: 'q2',
    sectionId: 's',
    topic: 'Topic B',
    prompt: '3 x 3',
    options: ['9', '6'],
    correctIndex: 0,
  ),
];

void main() {
  group('DrillEngine.resolve', () {
    test('grades a correct answer and advances', () {
      final engine = DrillEngine(questions: _questions, negMarking: false);

      final result = engine.resolve(1);

      expect(result.outcome, AnswerOutcome.correct);
      expect(result.scoreDelta, 1);
      expect(result.isFinished, isFalse);
      expect(engine.correct, 1);
      expect(engine.index, 1);
      expect(engine.current.id, 'q2');
    });

    test('does not penalise wrong answers when negative marking is off', () {
      final engine = DrillEngine(questions: _questions, negMarking: false);

      final result = engine.resolve(0);

      expect(result.outcome, AnswerOutcome.wrong);
      expect(result.scoreDelta, 0);
      expect(engine.score, 0);
      expect(engine.wrong, 1);
    });

    test('deducts a quarter mark when negative marking is on', () {
      final engine = DrillEngine(questions: _questions, negMarking: true);

      engine.resolve(0);

      expect(engine.score, -DrillEngine.penalty);
    });

    test('skipping costs nothing and is counted separately', () {
      final engine = DrillEngine(questions: _questions, negMarking: true);

      final result = engine.resolve(null);

      expect(result.outcome, AnswerOutcome.skipped);
      expect(engine.score, 0);
      expect(engine.skipped, 1);
      expect(engine.wrong, 0);
    });

    test('reports attempts for answered questions only', () {
      final seen = <String, bool>{};
      final engine = DrillEngine(
        questions: _questions,
        negMarking: false,
        onAttempt: ({required topic, required wasCorrect}) =>
            seen[topic] = wasCorrect,
      );

      engine.resolve(1); // Topic A, correct
      engine.resolve(null); // Topic B, skipped

      expect(seen, {'Topic A': true});
    });

    test('flags the final question and refuses further calls', () {
      final engine = DrillEngine(questions: _questions, negMarking: false);

      engine.resolve(1);
      final last = engine.resolve(0);

      expect(last.isFinished, isTrue);
      expect(engine.isFinished, isTrue);
      expect(() => engine.resolve(0), throwsStateError);
    });
  });

  group('DrillEngine.buildEntry', () {
    test('summarises the run', () {
      final engine = DrillEngine(questions: _questions, negMarking: true);
      engine.resolve(1); // correct
      engine.resolve(1); // wrong

      final entry = engine.buildEntry(title: 'Mixed drill');

      expect(entry.total, 2);
      expect(entry.correct, 1);
      expect(entry.wrong, 1);
      expect(entry.skipped, 0);
      expect(entry.score, 1 - DrillEngine.penalty);
      expect(entry.accuracy, 0.5);
      expect(entry.accuracyPercent, 50);
    });

    test('accuracy ignores skipped questions', () {
      final engine = DrillEngine(questions: _questions, negMarking: false);
      engine.resolve(1); // correct
      engine.resolve(null); // skipped

      final entry = engine.buildEntry(title: 'Mixed drill');

      expect(entry.accuracy, 1.0);
    });
  });

  group('DrillEngine.shuffled', () {
    test('caps the run at the requested limit', () {
      final engine = DrillEngine.shuffled(
        pool: _questions,
        negMarking: false,
        limit: 1,
      );

      expect(engine.total, 1);
    });

    test('never asks for more questions than the pool holds', () {
      final engine = DrillEngine.shuffled(
        pool: _questions,
        negMarking: false,
        limit: 50,
      );

      expect(engine.total, 2);
    });
  });
}
