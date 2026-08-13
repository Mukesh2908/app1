import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../services/purchase/purchase_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Shown when a locked section or the Game Lab is tapped.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key, this.reason});

  /// What the user just tried to open, used to open with the right pitch.
  final String? reason;

  /// Pushes the paywall and resolves once it closes.
  static Future<void> show(BuildContext context, {String? reason}) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => PaywallScreen(reason: reason)),
    );
  }

  static const List<(IconData, String, String)> _benefits = [
    (
      Icons.grid_view,
      'Every section',
      'All syllabus sections, not just the first three',
    ),
    (
      Icons.sports_esports_outlined,
      'Game Lab',
      'Three reflex modes that sharpen mental maths',
    ),
    (
      Icons.block,
      'No ads',
      'Banners and interstitials switch off for good',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final purchases = context.watch<PurchaseService>();
    final unlocked = context.watch<AppState>().fullAccessUnlocked;

    return Scaffold(
      appBar: AppBar(title: const Text('Full access')),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.panelDecoration(
              context,
              border: theme.colorScheme.primary,
            ),
            child: Column(
              children: [
                Icon(
                  unlocked ? Icons.verified : Icons.lock_open,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 14),
                Text(
                  unlocked ? 'Full access is active' : 'Unlock the full app',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  unlocked
                      ? 'Everything is open. Thanks for the support.'
                      : reason ??
                          'One purchase, kept forever. No subscription.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final (icon, title, blurb) in _benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _Benefit(icon: icon, title: title, blurb: blurb),
            ),
          const SizedBox(height: 12),
          if (!unlocked) ...[
            if (purchases.lastError != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.negative.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppTheme.negative, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        purchases.lastError!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            FilledButton(
              onPressed:
                  purchases.isAvailable && !purchases.isBusy ? purchases.buy : null,
              child: purchases.isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      purchases.priceLabel == null
                          ? 'Unlock full access'
                          : 'Unlock for ${purchases.priceLabel}',
                    ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: purchases.isBusy ? null : purchases.restore,
              child: const Text('Restore purchase'),
            ),
            if (!purchases.isAvailable) ...[
              const SizedBox(height: 14),
              Text(
                'The store is not reachable on this device right now, so the '
                'purchase cannot be started. The first '
                '${Content.freeSectionCount} sections stay open.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ] else
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to practice'),
            ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({
    required this.icon,
    required this.title,
    required this.blurb,
  });

  final IconData icon;
  final String title;
  final String blurb;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panelDecoration(context),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  blurb,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
