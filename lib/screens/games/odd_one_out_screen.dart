import 'dart:math';

import 'package:flutter/material.dart';

import '../../engine/reflex_game_logic.dart';
import '../../widgets/reflex_game_view.dart';

/// A number-property rule is named; find the value that breaks it.
class OddOneOutScreen extends StatefulWidget {
  const OddOneOutScreen({super.key});

  static const Color accent = Color(0xFF8B5CF6);

  @override
  State<OddOneOutScreen> createState() => _OddOneOutScreenState();
}

class _NumberRule {
  const _NumberRule(this.label, this.test);

  /// Reads as "Not ___" in the prompt.
  final String label;
  final bool Function(int value) test;
}

class _OddOneOutScreenState extends State<OddOneOutScreen>
    with ReflexGameLogic {
  static final List<int> _pool = List<int>.generate(98, (i) => i + 2);

  static final List<_NumberRule> _rules = [
    _NumberRule('a multiple of 3', (n) => n % 3 == 0),
    _NumberRule('an even number', (n) => n.isEven),
    _NumberRule('a multiple of 5', (n) => n % 5 == 0),
    _NumberRule('a prime', _isPrime),
    _NumberRule('a perfect square', _isPerfectSquare),
  ];

  static bool _isPrime(int n) {
    if (n < 2) return false;
    for (var i = 2; i * i <= n; i++) {
      if (n % i == 0) return false;
    }
    return true;
  }

  static bool _isPerfectSquare(int n) {
    final root = sqrt(n).round();
    return root * root == n;
  }

  @override
  String get gameTitle => 'Odd One Out';

  @override
  Duration get roundLimit => const Duration(seconds: 6);

  @override
  ReflexRound buildRound(Random random, int roundNumber) {
    final rule = _rules[random.nextInt(_rules.length)];

    final matching = _pool.where(rule.test).toList()..shuffle(random);
    final breaking = _pool.where((n) => !rule.test(n)).toList()..shuffle(random);

    final odd = breaking.first;
    final numbers = [...matching.take(3), odd]..shuffle(random);

    return ReflexRound(
      prompt: 'Not ${rule.label}',
      options: numbers.map((value) => '$value').toList(),
      correctIndex: numbers.indexOf(odd),
      hint: 'Three follow the rule. Tap the one that does not.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReflexGameView.of(
      this,
      tagline: 'A rule appears with four numbers. Tap the number that breaks '
          'the rule before time runs out.',
      accent: OddOneOutScreen.accent,
    );
  }
}
