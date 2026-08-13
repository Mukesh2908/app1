import 'package:flutter/material.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';

/// Prompt plus tappable options, with an optional revealed answer state.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.onSelect,
    this.selectedIndex,
    this.revealed = false,
    this.topicLabel,
  });

  final Question question;
  final ValueChanged<int> onSelect;

  /// The option the user tapped, if any.
  final int? selectedIndex;

  /// When true the correct answer is highlighted and taps are ignored.
  final bool revealed;

  final String? topicLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.panelDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (topicLabel ?? question.topic).toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                question.prompt,
                style: theme.textTheme.titleMedium?.copyWith(
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: question.options[i],
              index: i,
              state: _stateFor(i),
              onTap: revealed ? null : () => onSelect(i),
            ),
          ),
        if (revealed && question.explanation != null) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.explanation!,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  _OptionState _stateFor(int index) {
    if (!revealed) {
      return selectedIndex == index ? _OptionState.selected : _OptionState.idle;
    }
    if (index == question.correctIndex) return _OptionState.correct;
    if (index == selectedIndex) return _OptionState.wrong;
    return _OptionState.idle;
  }
}

enum _OptionState { idle, selected, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.index,
    required this.state,
    this.onTap,
  });

  final String label;
  final int index;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color accent = switch (state) {
      _OptionState.idle => theme.colorScheme.outlineVariant,
      _OptionState.selected => theme.colorScheme.primary,
      _OptionState.correct => AppTheme.positive,
      _OptionState.wrong => AppTheme.negative,
    };
    final bool highlighted = state != _OptionState.idle;

    return Material(
      color: highlighted
          ? accent.withValues(alpha: 0.10)
          : AppTheme.panel(context),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted
                  ? accent
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: highlighted ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: highlighted
                      ? accent
                      : theme.colorScheme.surfaceContainerHighest,
                ),
                child: Text(
                  String.fromCharCode(65 + index),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight:
                        highlighted ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (state == _OptionState.correct)
                const Icon(Icons.check_circle, color: AppTheme.positive)
              else if (state == _OptionState.wrong)
                const Icon(Icons.cancel, color: AppTheme.negative),
            ],
          ),
        ),
      ),
    );
  }
}
