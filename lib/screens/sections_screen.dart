import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../models/section.dart';
import '../models/weak_area_stat.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'drill_screen.dart';
import 'paywall_screen.dart';

/// Browse the syllabus and launch a drill from any section.
class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  void _open(BuildContext context, Section section, {required bool locked}) {
    if (locked) {
      PaywallScreen.show(
        context,
        reason: '${section.title} is part of full access.',
      );
      return;
    }

    startDrill(
      context,
      title: section.title,
      questions: Content.questionsFor(section.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final stats = state.weakAreaStats;

    return Scaffold(
      appBar: AppBar(title: const Text('Sections')),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          Text(
            'Pick a topic to drill. Each run grades itself and files the result '
            'in your passbook.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          for (final (index, section) in Content.sections.indexed)
            Builder(
              builder: (context) {
                final locked = !state.isSectionUnlocked(index);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SectionCard(
                    section: section,
                    questionCount: Content.questionsFor(section.id).length,
                    accuracy: locked ? null : _accuracyFor(section, stats),
                    locked: locked,
                    onTap: () => _open(context, section, locked: locked),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Average accuracy across the topics that appear in [section].
  double? _accuracyFor(Section section, Map<String, WeakAreaStat> stats) {
    final topics = Content.questionsFor(section.id)
        .map((question) => question.topic)
        .toSet();

    var attempted = 0;
    var correct = 0;
    for (final topic in topics) {
      final stat = stats[topic];
      if (stat == null) continue;
      attempted += stat.attempted;
      correct += stat.correct;
    }
    return attempted == 0 ? null : correct / attempted;
  }
}

/// Tappable row describing one syllabus section.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.section,
    required this.questionCount,
    required this.onTap,
    this.accuracy,
    this.locked = false,
  });

  final Section section;
  final int questionCount;
  final VoidCallback onTap;

  /// Rolling accuracy for this section, or null when never attempted.
  final double? accuracy;

  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppTheme.panel(context),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.panelDecoration(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: section.accent.withValues(alpha: locked ? 0.08 : 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  locked ? Icons.lock_outline : section.icon,
                  color: locked
                      ? theme.colorScheme.onSurfaceVariant
                      : section.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            section.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (locked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.caution.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'PRO',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppTheme.caution,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      section.blurb,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (accuracy != null && !locked) ...[
                      AccuracyBar(accuracy: accuracy!, height: 6),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      '$questionCount questions',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
