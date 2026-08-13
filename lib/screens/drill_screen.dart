import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engine/drill_engine.dart';
import '../models/question.dart';
import '../services/ads/ads_service.dart';
import '../services/leaderboard_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/question_card.dart';
import 'session_summary_screen.dart';

/// A paced, self-marking run through a fixed set of questions.
class DrillScreen extends StatefulWidget {
  const DrillScreen({
    super.key,
    required this.title,
    required this.questions,
    this.questionLimit = 10,
  });

  final String title;
  final List<Question> questions;
  final int questionLimit;

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  late final AppState _appState;
  late final AdsService _ads;
  late final LeaderboardService _leaderboard;
  late final DrillEngine _engine;
  int? _selected;
  DrillResolution? _resolution;

  @override
  void initState() {
    super.initState();
    // Held for the life of the drill so the engine and the finish handler keep
    // talking to the same store without touching context mid-run.
    _appState = context.read<AppState>();
    _ads = context.read<AdsService>();
    _leaderboard = context.read<LeaderboardService>();
    _engine = DrillEngine.shuffled(
      pool: widget.questions,
      negMarking: _appState.negMarking,
      limit: widget.questionLimit,
      onAttempt: _appState.recordAttempt,
      sounds: context.read<SoundService>(),
    );
  }

  bool get _revealed => _resolution != null;

  void _answer(int index) {
    if (_revealed) return;
    setState(() {
      _selected = index;
      _resolution = _engine.resolve(index);
    });
  }

  void _skip() {
    if (_revealed) return;
    setState(() {
      _selected = null;
      _resolution = _engine.resolve(null);
    });
  }

  void _next() {
    if (_engine.isFinished) {
      _finish();
      return;
    }
    setState(() {
      _selected = null;
      _resolution = null;
    });
  }

  void _finish() {
    final entry = _engine.buildEntry(title: widget.title);
    _appState.recordSession(entry);

    // Publishes in the background; a slow network must not hold up the
    // results screen.
    unawaited(_leaderboard.submitStanding());

    // Every third drill or blitz round earns an interstitial.
    _ads.onRoundCompleted(_appState.completedRounds);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SessionSummaryScreen(entry: entry),
      ),
    );
  }

  Future<void> _confirmQuit() async {
    if (_engine.index == 0) {
      Navigator.of(context).pop();
      return;
    }

    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave this drill?'),
        content: const Text(
          'Your progress in this drill will not be saved to the passbook.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Once the last question is graded the engine has advanced past the end,
    // so keep showing the question captured in the resolution.
    final question = _resolution?.question ?? _engine.current;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmQuit,
          ),
          title: Text(widget.title),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  // While a graded question is on screen the engine has already
                  // advanced, so count the question being shown, not the next.
                  '${_revealed ? _engine.index : _engine.position}'
                  ' / ${_engine.total}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _engine.progress,
                  minHeight: 6,
                  backgroundColor:
                      theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: AppTheme.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _ScoreStrip(engine: _engine),
                    const SizedBox(height: 16),
                    QuestionCard(
                      question: question,
                      selectedIndex: _selected,
                      revealed: _revealed,
                      onSelect: _answer,
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: _revealed
                    ? FilledButton.icon(
                        onPressed: _next,
                        icon: Icon(
                          _engine.isFinished
                              ? Icons.flag_outlined
                              : Icons.arrow_forward,
                        ),
                        label: Text(
                          _engine.isFinished ? 'See results' : 'Next question',
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: _skip,
                        icon: const Icon(Icons.redo),
                        label: const Text('Skip'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live correct / wrong / score readout shown above the question.
class _ScoreStrip extends StatelessWidget {
  const _ScoreStrip({required this.engine});

  final DrillEngine engine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget chip(IconData icon, String value, Color color) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        chip(Icons.check_circle_outline, '${engine.correct}', AppTheme.positive),
        chip(Icons.cancel_outlined, '${engine.wrong}', AppTheme.negative),
        chip(Icons.redo, '${engine.skipped}', theme.colorScheme.onSurfaceVariant),
        chip(
          Icons.stars_outlined,
          engine.score.toStringAsFixed(engine.negMarking ? 2 : 0),
          theme.colorScheme.primary,
        ),
      ],
    );
  }
}

/// Convenience entry point used by the home screen's quick-drill button.
Future<void> startDrill(
  BuildContext context, {
  required String title,
  required List<Question> questions,
  int questionLimit = 10,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => DrillScreen(
        title: title,
        questions: questions,
        questionLimit: questionLimit,
      ),
    ),
  );
}
