import 'dart:math';

import 'package:flutter/material.dart';

import '../../engine/reflex_game_logic.dart';
import '../../widgets/reflex_game_view.dart';

/// Mental arithmetic against the clock.
class NumberRushScreen extends StatefulWidget {
  const NumberRushScreen({super.key});

  static const Color accent = Color(0xFF4F7CFF);

  @override
  State<NumberRushScreen> createState() => _NumberRushScreenState();
}

class _NumberRushScreenState extends State<NumberRushScreen>
    with ReflexGameLogic {
  @override
  String get gameTitle => 'Number Rush';

  @override
  ReflexRound buildRound(Random random, int roundNumber) {
    // Multiplication only joins the pool once the player is warmed up.
    final tier = min(roundNumber ~/ 4, 3);
    final operators = roundNumber < 4 ? ['+', '-'] : ['+', '-', 'x'];
    final operator = operators[random.nextInt(operators.length)];

    final int a;
    final int b;
    final int answer;

    if (operator == 'x') {
      a = 2 + random.nextInt(9 + tier * 2);
      b = 2 + random.nextInt(9 + tier * 2);
      answer = a * b;
    } else if (operator == '-') {
      a = 12 + random.nextInt(40 + tier * 30);
      b = 1 + random.nextInt(a - 1);
      answer = a - b;
    } else {
      a = 5 + random.nextInt(40 + tier * 30);
      b = 5 + random.nextInt(40 + tier * 30);
      answer = a + b;
    }

    final options = _optionsAround(random, answer);
    return ReflexRound(
      prompt: '$a $operator $b',
      options: options.map((value) => '$value').toList(),
      correctIndex: options.indexOf(answer),
    );
  }

  /// Four distinct non-negative candidates, one of which is [answer].
  List<int> _optionsAround(Random random, int answer) {
    final values = <int>{answer};
    while (values.length < 4) {
      final delta = 1 + random.nextInt(9);
      final candidate = random.nextBool() ? answer + delta : answer - delta;
      if (candidate >= 0) values.add(candidate);
    }
    return values.toList()..shuffle(random);
  }

  @override
  Widget build(BuildContext context) {
    return ReflexGameView.of(
      this,
      tagline: 'Solve the sum before the bar runs out. '
          'Streaks multiply your score.',
      accent: NumberRushScreen.accent,
    );
  }
}
