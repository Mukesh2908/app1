import 'package:flutter/material.dart';

import '../models/passbook_entry.dart';
import '../theme/app_theme.dart';
import '../utils/formatting.dart';
import '../widgets/common.dart';

/// Shown once a drill, blitz round or game finishes.
class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({
    super.key,
    required this.entry,
    this.headline,
    this.footnote,
  });

  final PassbookEntry entry;

  /// Overrides the default congratulation line.
  final String? headline;

  /// Extra line under the hero card, e.g. a new-record notice.
  final String? footnote;

  String get _verdict {
    if (headline != null) return headline!;
    final accuracy = entry.accuracy;
    if (entry.correct + entry.wrong == 0) return 'Nothing attempted';
    if (accuracy >= 0.9) return 'Excellent run';
    if (accuracy >= 0.7) return 'Solid work';
    if (accuracy >= 0.5) return 'Room to sharpen';
    return 'Worth a rematch';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppTheme.accuracyColor(entry.accuracy);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('${entry.mode.label} complete'),
      ),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.panelDecoration(context, border: accent),
              child: Column(
                children: [
                  Text(
                    _verdict,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${entry.accuracyPercent}%',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  Text(
                    'accuracy',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AccuracyBar(accuracy: entry.accuracy, showLabel: false),
                ],
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.caution.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events,
                        color: AppTheme.caution, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        footnote!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Correct',
                    value: '${entry.correct}',
                    icon: Icons.check_circle_outline,
                    accent: AppTheme.positive,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Wrong',
                    value: '${entry.wrong}',
                    icon: Icons.cancel_outlined,
                    accent: AppTheme.negative,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Skipped',
                    value: '${entry.skipped}',
                    icon: Icons.redo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Score',
                    value: formatScore(entry.score),
                    icon: Icons.stars_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Time taken',
                    value: formatDuration(entry.elapsed),
                    icon: Icons.timer_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Per question',
                    value: formatDuration(entry.pace),
                    icon: Icons.bolt_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}
