import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engine/drill_engine.dart';
import '../models/passbook_entry.dart';
import '../models/question.dart';
import '../services/ads/ads_service.dart';
import '../services/leaderboard_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/question_card.dart';
import 'session_summary_screen.dart';

/// A ninety-second sprint: answer as many as possible, no skipping.
class BlitzScreen extends StatefulWidget {
  const BlitzScreen({super.key, required this.questions});

  final List<Question> questions;

  static const Duration roundLength = Duration(seconds: 90);

  @override
  State<BlitzScreen> createState() => _BlitzScreenState();
}

class _BlitzScreenState extends State<BlitzScreen> {
  late final AppState _appState;
  late final AdsService _ads;
  late final LeaderboardService _leaderboard;
  late final DrillEngine _engine;
  Timer? _ticker;
  int _secondsLeft = BlitzScreen.roundLength.inSeconds;
  int? _selected;
  DrillResolution? _resolution;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _appState = context.read<AppState>();
    _ads = context.read<AdsService>();
    _leaderboard = context.read<LeaderboardService>();
    _engine = DrillEngine.shuffled(
      pool: widget.questions,
      // A blitz rewards speed, so wrong answers never cost marks here.
      negMarking: false,
      onAttempt: _appState.recordAttempt,
      sounds: context.read<SoundService>(),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _finish();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _answer(int index) async {
    if (_resolution != null || _finished) return;

    setState(() {
      _selected = index;
      _resolution = _engine.resolve(index);
    });

    // Hold the reveal just long enough to register, then move on.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted || _finished) return;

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
    if (_finished) return;
    _finished = true;
    _ticker?.cancel();

    final entry = _engine.buildEntry(
      title: 'Blitz round',
      mode: SessionMode.blitz,
    );
    _appState.recordSession(entry);
    final isRecord = _appState.submitBlitzScore(entry.correct);

    // Publishes in the background; a slow network must not hold up the
    // results screen.
    unawaited(_leaderboard.submitStanding());

    // Every third drill or blitz round earns an interstitial.
    _ads.onRoundCompleted(_appState.completedRounds);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SessionSummaryScreen(
          entry: entry,
          headline: '${entry.correct} solved in 90 seconds',
          footnote: isRecord ? 'New blitz record: ${entry.correct}' : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = _resolution?.question ??
        (_engine.isFinished ? null : _engine.current);
    final urgent = _secondsLeft <= 15;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _finish,
          ),
          title: const Text('Blitz'),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: urgent
                          ? AppTheme.negative
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_secondsLeft < 0 ? 0 : _secondsLeft}s',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: urgent
                            ? AppTheme.negative
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: question == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_secondsLeft / BlitzScreen.roundLength.inSeconds)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.4),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          urgent ? AppTheme.negative : theme.colorScheme.primary,
                        ),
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_engine.correct}',
                                style:
                                    theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.positive,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'solved',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          QuestionCard(
                            question: question,
                            selectedIndex: _selected,
                            revealed: _resolution != null,
                            onSelect: _answer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
