import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/sections_screen.dart';
import 'services/ads/ads_service.dart';
import 'services/leaderboard_service.dart';
import 'services/purchase/purchase_service.dart';
import 'services/sound_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class AptitudeLabApp extends StatelessWidget {
  const AptitudeLabApp({
    super.key,
    required this.appState,
    required this.sounds,
    required this.ads,
    required this.purchases,
    required this.leaderboard,
  });

  /// Loaded before the app starts, so the first frame already has real data.
  final AppState appState;

  /// Feedback cues, shared by the drill engine and every Game Lab mode.
  final SoundService sounds;

  /// Banner and interstitial serving.
  final AdsService ads;

  /// Store access behind the paywall.
  final PurchaseService purchases;

  /// Ranking data for the Ranks tab.
  final LeaderboardService leaderboard;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState),
        Provider<SoundService>.value(value: sounds),
        Provider<AdsService>.value(value: ads),
        ChangeNotifierProvider<PurchaseService>.value(value: purchases),
        Provider<LeaderboardService>.value(value: leaderboard),
      ],
      child: MaterialApp(
        title: 'Aptitude Lab',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const RootShell(),
      ),
    );
  }
}

/// Bottom-navigation host for the four top-level destinations.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            SectionsScreen(),
            ProgressScreen(),
            LeaderboardScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Sections',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Ranks',
          ),
        ],
      ),
    );
  }
}
