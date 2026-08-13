import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'paywall_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    // Captured before the await so nothing reaches for a stale context after.
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This clears your passbook, topic statistics and blitz record. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.negative),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    state.resetProgress();
    messenger.showSnackBar(
      const SnackBar(content: Text('Progress cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          const SectionHeader(title: 'Exam rules'),
          // A Material rather than a decorated Container, so the tile's ink
          // splash is not painted behind an opaque background.
          Material(
            color: AppTheme.panel(context),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: SwitchListTile(
              value: state.negMarking,
              onChanged: (value) =>
                  context.read<AppState>().negMarking = value,
              title: const Text('Negative marking'),
              subtitle: const Text(
                'Deduct 0.25 marks for every wrong answer in drills',
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Feedback'),
          Material(
            color: AppTheme.panel(context),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: SwitchListTile(
              value: state.soundEnabled,
              onChanged: (value) =>
                  context.read<AppState>().soundEnabled = value,
              title: const Text('Answer sounds'),
              subtitle: const Text(
                'Play a short cue for every right and wrong answer',
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Access'),
          Material(
            color: AppTheme.panel(context),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Icon(
                state.fullAccessUnlocked
                    ? Icons.verified
                    : Icons.workspace_premium,
                color: state.fullAccessUnlocked
                    ? AppTheme.positive
                    : AppTheme.caution,
              ),
              title: Text(
                state.fullAccessUnlocked ? 'Full access' : 'Free plan',
              ),
              subtitle: Text(
                state.fullAccessUnlocked
                    ? 'Every section, the Game Lab and no ads'
                    : 'First ${Content.freeSectionCount} sections, ads on',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => PaywallScreen.show(context),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Your records'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.panelDecoration(context),
            child: Column(
              children: [
                _Record(
                  label: 'Blitz high score',
                  value: '${state.blitzHighScore}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Sessions completed',
                  value: '${state.sessionsCompleted}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Questions attempted',
                  value: '${state.questionsAttempted}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Lifetime accuracy',
                  value: '${(state.lifetimeAccuracy * 100).round()}%',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Data'),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.negative,
              side: const BorderSide(color: AppTheme.negative),
            ),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Reset all progress'),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Aptitude Lab',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Record extends StatelessWidget {
  const _Record({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
