import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppState get _state => AppState.instance;

  Future<void> _confirmReset() async {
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

    if (confirmed != true || !mounted) return;

    setState(_state.resetProgress);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Progress cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          const SectionHeader(title: 'Exam rules'),
          Container(
            decoration: AppTheme.panelDecoration(context),
            child: SwitchListTile(
              value: _state.negMarking,
              onChanged: (value) => setState(() => _state.negMarking = value),
              title: const Text('Negative marking'),
              subtitle: const Text(
                'Deduct 0.25 marks for every wrong answer in drills',
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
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
                  value: '${_state.blitzHighScore}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Sessions completed',
                  value: '${_state.sessionsCompleted}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Questions attempted',
                  value: '${_state.questionsAttempted}',
                ),
                const Divider(height: 22),
                _Record(
                  label: 'Lifetime accuracy',
                  value: '${(_state.lifetimeAccuracy * 100).round()}%',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Data'),
          OutlinedButton.icon(
            onPressed: _confirmReset,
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
