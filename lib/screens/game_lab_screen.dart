import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'games/number_rush_screen.dart';
import 'games/odd_one_out_screen.dart';
import 'games/sign_snap_screen.dart';

/// Catalogue entry for a Game Lab mode.
class GameLabMode {
  const GameLabMode({
    required this.id,
    required this.title,
    required this.blurb,
    required this.icon,
    required this.accent,
    required this.builder,
  });

  final String id;
  final String title;
  final String blurb;
  final IconData icon;
  final Color accent;
  final WidgetBuilder builder;
}

const List<GameLabMode> gameLabModes = [
  GameLabMode(
    id: 'number_rush',
    title: 'Number Rush',
    blurb: 'Rapid-fire arithmetic with a streak multiplier',
    icon: Icons.calculate_outlined,
    accent: NumberRushScreen.accent,
    builder: _buildNumberRush,
  ),
  GameLabMode(
    id: 'sign_snap',
    title: 'Sign Snap',
    blurb: 'Less than, equal to or greater than - in four seconds',
    icon: Icons.compare_arrows,
    accent: SignSnapScreen.accent,
    builder: _buildSignSnap,
  ),
  GameLabMode(
    id: 'odd_one_out',
    title: 'Odd One Out',
    blurb: 'Spot the number that breaks the rule',
    icon: Icons.filter_alt_outlined,
    accent: OddOneOutScreen.accent,
    builder: _buildOddOneOut,
  ),
];

Widget _buildNumberRush(BuildContext context) => const NumberRushScreen();
Widget _buildSignSnap(BuildContext context) => const SignSnapScreen();
Widget _buildOddOneOut(BuildContext context) => const OddOneOutScreen();

/// Menu of the reflex mini-games.
class GameLabScreen extends StatelessWidget {
  const GameLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Game Lab')),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          Text(
            'Short reflex drills that sharpen the mental maths you need under '
            'exam pressure.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Modes'),
          for (final mode in gameLabModes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ModeCard(mode: mode),
            ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.mode});

  final GameLabMode mode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppTheme.panel(context),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: mode.builder),
        ),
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
                  color: mode.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(mode.icon, color: mode.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      mode.blurb,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
