import 'package:flutter/material.dart';

import '../engine/reflex_game_logic.dart';
import '../theme/app_theme.dart';

/// Shared presentation for every Game Lab mode.
///
/// The mode owns the logic through `ReflexGameLogic`; this widget renders it so
/// all modes look and feel identical.
class ReflexGameView extends StatelessWidget {
  const ReflexGameView({
    super.key,
    required this.title,
    required this.tagline,
    required this.accent,
    required this.round,
    required this.score,
    required this.streak,
    required this.lives,
    required this.startingLives,
    required this.secondsLeft,
    required this.roundProgress,
    required this.isRunning,
    required this.isOver,
    required this.hits,
    required this.misses,
    required this.bestStreak,
    required this.lastResolution,
    required this.onSelect,
    required this.onStart,
  });

  final String title;
  final String tagline;
  final Color accent;

  final ReflexRound? round;
  final int score;
  final int streak;
  final int lives;
  final int startingLives;
  final int secondsLeft;
  final double roundProgress;
  final bool isRunning;
  final bool isOver;
  final int hits;
  final int misses;
  final int bestStreak;
  final ReflexResolution? lastResolution;

  final ValueChanged<int> onSelect;
  final VoidCallback onStart;

  /// Builds the view straight from a mode's mixin state.
  factory ReflexGameView.of(
    ReflexGameLogic<StatefulWidget> logic, {
    required String tagline,
    required Color accent,
  }) {
    return ReflexGameView(
      title: logic.gameTitle,
      tagline: tagline,
      accent: accent,
      round: logic.round,
      score: logic.score,
      streak: logic.streak,
      lives: logic.lives,
      startingLives: logic.startingLives,
      secondsLeft: logic.secondsLeft,
      roundProgress: logic.roundProgress,
      isRunning: logic.isRunning,
      isOver: logic.isOver,
      hits: logic.hits,
      misses: logic.misses,
      bestStreak: logic.bestStreak,
      lastResolution: logic.lastResolution,
      onSelect: logic.resolve,
      onStart: logic.startGame,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: switch ((isRunning, isOver)) {
            (true, _) => _PlayView(
                round: round,
                accent: accent,
                score: score,
                streak: streak,
                lives: lives,
                startingLives: startingLives,
                secondsLeft: secondsLeft,
                roundProgress: roundProgress,
                lastResolution: lastResolution,
                onSelect: onSelect,
              ),
            (false, true) => _GameOverView(
                accent: accent,
                score: score,
                hits: hits,
                misses: misses,
                bestStreak: bestStreak,
                onStart: onStart,
              ),
            (false, false) => _ReadyView(
                title: title,
                tagline: tagline,
                accent: accent,
                startingLives: startingLives,
                onStart: onStart,
              ),
          },
        ),
      ),
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.title,
    required this.tagline,
    required this.accent,
    required this.startingLives,
    required this.onStart,
  });

  final String title;
  final String tagline;
  final Color accent;
  final int startingLives;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: AppTheme.panelDecoration(context, border: accent),
          child: Column(
            children: [
              Icon(Icons.bolt, size: 44, color: accent),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '60 seconds  -  $startingLives lives  -  5s per round',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start'),
        ),
      ],
    );
  }
}

class _PlayView extends StatelessWidget {
  const _PlayView({
    required this.round,
    required this.accent,
    required this.score,
    required this.streak,
    required this.lives,
    required this.startingLives,
    required this.secondsLeft,
    required this.roundProgress,
    required this.lastResolution,
    required this.onSelect,
  });

  final ReflexRound? round;
  final Color accent;
  final int score;
  final int streak;
  final int lives;
  final int startingLives;
  final int secondsLeft;
  final double roundProgress;
  final ReflexResolution? lastResolution;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = round;
    if (active == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final options = active.options;
    final columns = options.length == 3 ? 3 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Badge(
              icon: Icons.stars,
              label: '$score',
              color: accent,
            ),
            _Badge(
              icon: Icons.local_fire_department,
              label: streak > 0 ? 'x$streak' : '-',
              color: streak > 1 ? AppTheme.caution : theme.disabledColor,
            ),
            Row(
              children: [
                for (var i = 0; i < startingLives; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 3),
                    child: Icon(
                      i < lives ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: i < lives
                          ? AppTheme.negative
                          : theme.disabledColor,
                    ),
                  ),
              ],
            ),
            _Badge(
              icon: Icons.timer_outlined,
              label: '${secondsLeft < 0 ? 0 : secondsLeft}s',
              color: secondsLeft <= 10
                  ? AppTheme.negative
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: roundProgress,
            minHeight: 5,
            backgroundColor:
                theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation<Color>(
              roundProgress < 0.3 ? AppTheme.negative : accent,
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (lastResolution != null)
                  _FeedbackChip(resolution: lastResolution!),
                const SizedBox(height: 16),
                FittedBox(
                  child: Text(
                    active.prompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (active.hint != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    active.hint!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: columns == 3 ? 1.5 : 2.4,
          children: [
            for (var i = 0; i < options.length; i++)
              _AnswerButton(
                label: options[i],
                accent: accent,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ],
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppTheme.panel(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.5), width: 1.4),
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                label,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackChip extends StatelessWidget {
  const _FeedbackChip({required this.resolution});

  final ReflexResolution resolution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final correct = resolution.wasCorrect;
    final color = correct ? AppTheme.positive : AppTheme.negative;
    final String label;
    if (correct) {
      label = '+${resolution.scoreDelta}';
    } else if (resolution.timedOut) {
      label = 'Too slow';
    } else {
      label = 'Missed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _GameOverView extends StatelessWidget {
  const _GameOverView({
    required this.accent,
    required this.score,
    required this.hits,
    required this.misses,
    required this.bestStreak,
    required this.onStart,
  });

  final Color accent;
  final int score;
  final int hits;
  final int misses;
  final int bestStreak;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attempted = hits + misses;
    final accuracy = attempted == 0 ? 0.0 : hits / attempted;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: AppTheme.panelDecoration(context, border: accent),
          child: Column(
            children: [
              Text(
                'Run over',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '$score',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              Text(
                'points',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Summary(label: 'Hits', value: '$hits'),
                  _Summary(label: 'Misses', value: '$misses'),
                  _Summary(
                    label: 'Accuracy',
                    value: '${(accuracy * 100).round()}%',
                  ),
                  _Summary(label: 'Best run', value: 'x$bestStreak'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.refresh),
          label: const Text('Play again'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to Game Lab'),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
