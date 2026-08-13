import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/leaderboard_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Ranks players by lifetime accuracy.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late final AppState _appState;
  late final LeaderboardService _service;
  late Future<LeaderboardSnapshot> _future;
  int _knownSessionCount = 0;

  @override
  void initState() {
    super.initState();
    _appState = context.read<AppState>();
    _service = context.read<LeaderboardService>();
    _knownSessionCount = _appState.sessionsCompleted;
    _future = _service.fetchTop();
    _appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    super.dispose();
  }

  /// Refetch once a session lands, but ignore the per-question chatter that
  /// arrives while a drill is still running.
  void _onStateChanged() {
    if (_appState.sessionsCompleted == _knownSessionCount) return;
    _knownSessionCount = _appState.sessionsCompleted;
    if (mounted) _refresh();
  }

  Future<void> _refresh() async {
    final future = _service.fetchTop();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<LeaderboardSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'Leaderboard unavailable',
              message: '${snapshot.error}',
              action: FilledButton(
                onPressed: _refresh,
                child: const Text('Try again'),
              ),
            );
          }

          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: AppTheme.pagePadding,
              children: [
                _Header(snapshot: data),
                const SizedBox(height: 18),
                SectionHeader(title: 'Top ${data.top.length}'),
                for (var i = 0; i < data.top.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RankRow(rank: i + 1, entry: data.top[i]),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.snapshot});

  final LeaderboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = snapshot.currentUser;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                snapshot.isLive ? Icons.public : Icons.people_outline,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                snapshot.isLive
                    ? '${snapshot.totalPlayers} players ranked'
                    : 'Practice board - ${snapshot.totalPlayers} players',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (me == null)
            Text(
              'Answer $leaderboardMinQuestions questions to claim your place '
              'on the board.',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your rank',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '#${snapshot.currentUserRank}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${me.accuracyPercent}% accuracy',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accuracyColor(me.accuracy),
                      ),
                    ),
                    Text(
                      '${me.questions} questions - ${me.sessions} sessions',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlight = entry.isCurrentUser;
    final medal = switch (rank) {
      1 => const Color(0xFFD4AF37),
      2 => const Color(0xFF9CA3AF),
      3 => const Color(0xFFB87333),
      _ => null,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: AppTheme.panelDecoration(
        context,
        border: highlight ? theme.colorScheme.primary : null,
      ).copyWith(
        color: highlight
            ? theme.colorScheme.primary.withValues(alpha: 0.07)
            : AppTheme.panel(context),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: medal != null
                ? Icon(Icons.emoji_events, size: 20, color: medal)
                : Text(
                    '$rank',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.displayName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                Text(
                  '${entry.questions} questions',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry.accuracyPercent}%',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.accuracyColor(entry.accuracy),
            ),
          ),
        ],
      ),
    );
  }
}
