import 'package:aptitude_lab/data/content.dart';
import 'package:aptitude_lab/screens/paywall_screen.dart';
import 'package:aptitude_lab/screens/sections_screen.dart';
import 'package:aptitude_lab/services/ads/ads_service.dart';
import 'package:aptitude_lab/services/purchase/purchase_service.dart';
import 'package:aptitude_lab/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// A store that is present and reports a price, without touching a platform.
class FakePurchaseService extends PurchaseService {
  FakePurchaseService({this.available = true});

  final bool available;
  int buyCalls = 0;
  int restoreCalls = 0;

  @override
  bool get isAvailable => available;

  @override
  String? get priceLabel => available ? '₹149' : null;

  @override
  bool get isBusy => false;

  @override
  String? get lastError => null;

  @override
  Future<void> buy() async => buyCalls++;

  @override
  Future<void> restore() async => restoreCalls++;
}

Widget _wrap(AppState state, PurchaseService purchases, Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>.value(value: state),
      ChangeNotifierProvider<PurchaseService>.value(value: purchases),
      Provider<AdsService>.value(value: NoOpAdsService()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  group('section gating', () {
    test('opens the first three sections and locks the rest', () {
      final state = AppState();

      expect(Content.freeSectionCount, 3);
      for (var i = 0; i < Content.sections.length; i++) {
        expect(state.isSectionUnlocked(i), i < 3, reason: 'section $i');
      }
    });

    test('unlocks everything once full access is granted', () {
      final state = AppState()..fullAccessUnlocked = true;

      for (var i = 0; i < Content.sections.length; i++) {
        expect(state.isSectionUnlocked(i), isTrue, reason: 'section $i');
      }
      expect(state.gameLabUnlocked, isTrue);
    });

    test('Game Lab is locked on the free plan', () {
      expect(AppState().gameLabUnlocked, isFalse);
    });

    test('resetting progress does not revoke a purchase', () {
      final state = AppState()..fullAccessUnlocked = true;

      state.resetProgress();

      expect(state.fullAccessUnlocked, isTrue);
    });
  });

  group('sections screen', () {
    testWidgets('marks locked sections and opens the paywall on tap',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = AppState();
      await tester.pumpWidget(
        _wrap(state, FakePurchaseService(), const SectionsScreen()),
      );

      final lockedCount = Content.sections.length - Content.freeSectionCount;
      expect(find.text('PRO'), findsNWidgets(lockedCount));

      // The fourth section is the first locked one.
      await tester.tap(find.text(Content.sections[3].title));
      await tester.pumpAndSettle();

      expect(find.byType(PaywallScreen), findsOneWidget);
      expect(find.textContaining('is part of full access'), findsOneWidget);
    });

    testWidgets('shows no locks once unlocked', (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = AppState()..fullAccessUnlocked = true;
      await tester.pumpWidget(
        _wrap(state, FakePurchaseService(), const SectionsScreen()),
      );

      expect(find.text('PRO'), findsNothing);
    });
  });

  group('paywall', () {
    testWidgets('offers the price and starts a purchase', (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final purchases = FakePurchaseService();
      await tester.pumpWidget(
        _wrap(AppState(), purchases, const PaywallScreen()),
      );

      expect(find.text('Unlock for ₹149'), findsOneWidget);

      await tester.tap(find.text('Unlock for ₹149'));
      await tester.pump();
      expect(purchases.buyCalls, 1);

      await tester.tap(find.text('Restore purchase'));
      await tester.pump();
      expect(purchases.restoreCalls, 1);
    });

    testWidgets('disables buying when the store is unreachable',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          AppState(),
          FakePurchaseService(available: false),
          const PaywallScreen(),
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.textContaining('store is not reachable'), findsOneWidget);
    });

    testWidgets('reports an active entitlement', (tester) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = AppState()..fullAccessUnlocked = true;
      await tester.pumpWidget(
        _wrap(state, FakePurchaseService(), const PaywallScreen()),
      );

      expect(find.text('Full access is active'), findsOneWidget);
      expect(find.text('Restore purchase'), findsNothing);
    });
  });

  group('UnavailablePurchaseService', () {
    test('reports no store and accepts calls', () async {
      final service = UnavailablePurchaseService();

      expect(service.isAvailable, isFalse);
      expect(service.priceLabel, isNull);
      await expectLater(service.buy(), completes);
      await expectLater(service.restore(), completes);
    });
  });
}
