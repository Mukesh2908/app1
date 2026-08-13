import 'package:aptitude_lab/engine/drill_engine.dart';
import 'package:aptitude_lab/models/question.dart';
import 'package:aptitude_lab/services/sound_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the cues an engine asks for, in order.
class RecordingSoundService implements SoundService {
  final List<String> played = [];

  @override
  void correct() => played.add('correct');

  @override
  void wrong() => played.add('wrong');

  @override
  Future<void> dispose() async {}
}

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
  late RecordingSoundService sounds;

  setUp(() => sounds = RecordingSoundService());

  group('drill engine cues', () {
    test('plays the confirmation cue on a correct answer', () {
      DrillEngine(questions: _questions, negMarking: false, sounds: sounds)
          .resolve(1);

      expect(sounds.played, ['correct']);
    });

    test('plays the miss cue on a wrong answer', () {
      DrillEngine(questions: _questions, negMarking: false, sounds: sounds)
          .resolve(0);

      expect(sounds.played, ['wrong']);
    });

    test('stays silent on a skip', () {
      DrillEngine(questions: _questions, negMarking: false, sounds: sounds)
          .resolve(null);

      expect(sounds.played, isEmpty);
    });

    test('fires once per resolve, in order', () {
      final engine = DrillEngine(
        questions: _questions,
        negMarking: false,
        sounds: sounds,
      );

      engine.resolve(1); // correct
      engine.resolve(1); // wrong

      expect(sounds.played, ['correct', 'wrong']);
    });

    test('an engine built without audio grades silently', () {
      // The default SilentSoundService must not throw when there is no plugin.
      final engine = DrillEngine(questions: _questions, negMarking: false);

      expect(() => engine.resolve(1), returnsNormally);
      expect(() => engine.resolve(0), returnsNormally);
    });
  });

  group('SilentSoundService', () {
    test('accepts every call without side effects', () async {
      const service = SilentSoundService();

      expect(service.correct, returnsNormally);
      expect(service.wrong, returnsNormally);
      await expectLater(service.dispose(), completes);
    });
  });
}
