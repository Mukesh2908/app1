import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../services/ads/ads_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'blitz_screen.dart';
import 'drill_screen.dart';
import 'game_lab_screen.dart';
import 'paywall_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

/// Dashboard: streak, headline numbers, quick actions and recent activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Watching the state means the dashboard refreshes itself the moment a
    // drill files its result - no manual setState on the way back.
    final state = context.watch<AppState>();
    final recent = state.passbookEntries.take(3).toList();
    final weak = state.weakTopics.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Aptitude Lab',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(context, const SettingsScreen()),
          ),
        ],
      ),
      // Collapses to nothing when ads are unavailable or switched off.
      bottomNavigationBar: context.read<AdsService>().bannerSlot(),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          _StreakCard(
            streak: state.dayStreak,
            accuracy: state.lifetimeAccuracy,
            attempted: state.questionsAttempted,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Sessions',
                  value: '${state.sessionsCompleted}',
                  icon: Icons.receipt_long_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Questions',
                  value: '${state.questionsAttempted}',
                  icon: Icons.help_outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Blitz best',
                  value: '${state.blitzHighScore}',
                  icon: Icons.bolt,
                  accent: AppTheme.caution,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Jump in'),
          _ActionCard(
            title: 'Quick drill',
            subtitle: '10 mixed questions, self-marking',
            icon: Icons.play_circle_outline,
            accent: theme.colorScheme.primary,
            onTap: () => startDrill(
              context,
              title: 'Mixed drill',
              questions: Content.questions,
            ),
          ),
          const SizedBox(height: 10),
          _ActionCard(
            title: 'Blitz',
            subtitle: '90 seconds - beat ${state.blitzHighScore}',
            icon: Icons.bolt,
            accent: AppTheme.caution,
            onTap: () => _push(context, BlitzScreen(questions: Content.questions)),
          ),
          const SizedBox(height: 10),
          _ActionCard(
            title: 'Game Lab',
            subtitle: state.gameLabUnlocked
                ? 'Reflex drills for mental maths'
                : 'Part of full access',
            icon: Icons.sports_esports_outlined,
            accent: const Color(0xFF8B5CF6),
            locked: !state.gameLabUnlocked,
            onTap: () => state.gameLabUnlocked
                ? _push(context, const GameLabScreen())
                : PaywallScreen.show(
                    context,
                    reason: 'The Game Lab is part of full access.',
                  ),
          ),
          if (weak.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionHeader(title: 'Needs work'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.panelDecoration(context),
              child: Column(
                children: [
                  for (var i = 0; i < weak.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            weak[i].topic,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: AccuracyBar(
                            accuracy: weak[i].accuracy,
                            height: 6,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionHeader(title: 'Recent sessions'),
            for (final entry in recent)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PassbookTile(entry: entry),
              ),
          ],
        ],
      ),
    );
  }
}

/// Hero panel showing the day streak and lifetime accuracy.
class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.streak,
    required this.accuracy,
    required this.attempted,
  });

  final int streak;
  final double accuracy;
  final int attempted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.72)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                streak == 0
                    ? 'Start a streak today'
                    : '$streak day${streak == 1 ? '' : 's'} in a row',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                attempted == 0 ? '--' : '${(accuracy * 100).round()}%',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'lifetime accuracy',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            attempted == 0
                ? 'Your first drill sets the baseline.'
                : 'Across $attempted questions',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

/// Large tappable row used for the primary home actions.
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.locked = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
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
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(locked ? Icons.lock_outline : icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                locked ? Icons.workspace_premium : Icons.chevron_right,
                color: locked
                    ? AppTheme.caution
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
