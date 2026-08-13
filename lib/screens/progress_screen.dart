import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/passbook_entry.dart';
import '../models/weak_area_stat.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatting.dart';
import '../widgets/common.dart';

/// Passbook history and weak-area analysis, side by side.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Progress'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Passbook'),
              Tab(text: 'Weak areas'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [PassbookTab(), WeakAreasTab()],
        ),
      ),
    );
  }
}

/// Reverse-chronological list of completed sessions.
class PassbookTab extends StatelessWidget {
  const PassbookTab({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<AppState>().passbookEntries;

    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No sessions yet',
        message:
            'Finish a drill, a blitz round or a Game Lab run and it will be '
            'filed here.',
      );
    }

    return ListView.separated(
      padding: AppTheme.pagePadding,
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) => PassbookTile(entry: entries[index]),
    );
  }
}

/// One row in the passbook.
class PassbookTile extends StatelessWidget {
  const PassbookTile({super.key, required this.entry});

  final PassbookEntry entry;

  IconData get _icon => switch (entry.mode) {
        SessionMode.drill => Icons.edit_note,
        SessionMode.blitz => Icons.bolt,
        SessionMode.gameLab => Icons.sports_esports_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppTheme.accuracyColor(entry.accuracy);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panelDecoration(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${entry.accuracyPercent}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.mode.label}  -  ${formatTimestamp(entry.recordedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _MiniStat(
                      icon: Icons.check,
                      value: '${entry.correct}',
                      color: AppTheme.positive,
                    ),
                    _MiniStat(
                      icon: Icons.close,
                      value: '${entry.wrong}',
                      color: AppTheme.negative,
                    ),
                    if (entry.skipped > 0)
                      _MiniStat(
                        icon: Icons.redo,
                        value: '${entry.skipped}',
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    _MiniStat(
                      icon: Icons.stars_outlined,
                      value: formatScore(entry.score),
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    _MiniStat(
                      icon: Icons.timer_outlined,
                      value: formatDuration(entry.elapsed),
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Topics ranked worst-first, so revision has an obvious starting point.
class WeakAreasTab extends StatelessWidget {
  const WeakAreasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ranked = context.watch<AppState>().rankedTopics;

    if (ranked.isEmpty) {
      return const EmptyState(
        icon: Icons.query_stats,
        title: 'Nothing measured yet',
        message:
            'Answer a few questions and this screen will rank your topics from '
            'weakest to strongest.',
      );
    }

    final weak = ranked.where((stat) => stat.isWeak).toList();

    return ListView(
      padding: AppTheme.pagePadding,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.panelDecoration(context),
          child: Row(
            children: [
              Icon(
                weak.isEmpty ? Icons.verified_outlined : Icons.warning_amber,
                color: weak.isEmpty ? AppTheme.positive : AppTheme.caution,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  weak.isEmpty
                      ? 'No weak topics right now. Keep the streak going.'
                      : '${weak.length} topic${weak.length == 1 ? '' : 's'} '
                          'below 60% accuracy. Start there.',
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Every topic, weakest first'),
        for (final stat in ranked)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TopicRow(stat: stat),
          ),
      ],
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.stat});

  final WeakAreaStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  stat.topic,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (stat.isWeak)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.negative.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'WEAK',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.negative,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          AccuracyBar(accuracy: stat.accuracy),
          const SizedBox(height: 6),
          Text(
            '${stat.correct} of ${stat.attempted} correct',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
