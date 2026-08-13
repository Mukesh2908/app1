import 'dart:math';

import 'package:flutter/material.dart';

import '../../engine/reflex_game_logic.dart';
import '../../widgets/reflex_game_view.dart';

/// Compare an expression against a number: less, equal or greater.
class SignSnapScreen extends StatefulWidget {
  const SignSnapScreen({super.key});

  static const Color accent = Color(0xFF00A88F);

  @override
  State<SignSnapScreen> createState() => _SignSnapScreenState();
}

class _SignSnapScreenState extends State<SignSnapScreen> with ReflexGameLogic {
  @override
  String get gameTitle => 'Sign Snap';

  @override
  Duration get roundLimit => const Duration(seconds: 4);

  @override
  ReflexRound buildRound(Random random, int roundNumber) {
    final tier = min(roundNumber ~/ 5, 3);
    final operator = random.nextBool() ? 'x' : '+';

    final a = 2 + random.nextInt(12 + tier * 4);
    final b = 2 + random.nextInt(9 + tier * 3);
    final left = operator == 'x' ? a * b : a + b;

    // A third of rounds are exact ties, which keeps the "=" option live.
    final variant = random.nextInt(3);
    final gap = 1 + random.nextInt(4 + tier * 3);
    final right = switch (variant) {
      0 => left,
      1 => left + gap,
      _ => max(0, left - gap),
    };

    final correctIndex = left < right
        ? 0
        : left == right
            ? 1
            : 2;

    return ReflexRound(
      prompt: '$a $operator $b   ?   $right',
      options: const ['<', '=', '>'],
      correctIndex: correctIndex,
      hint: 'How does the left side compare?',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReflexGameView.of(
      this,
      tagline: 'Decide whether the expression is smaller, equal to or larger '
          'than the number. Four seconds a round.',
      accent: SignSnapScreen.accent,
    );
  }
}
