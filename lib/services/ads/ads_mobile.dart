import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads_service.dart';

/// Google's public test units. Swap these for the real ids before release; the
/// test units are the only ones safe to click during development.
abstract final class AdUnits {
  static const String _androidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _iosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const String _androidInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _iosInterstitial =
      'ca-app-pub-3940256099942544/4411468910';

  static String get banner => Platform.isIOS ? _iosBanner : _androidBanner;

  static String get interstitial =>
      Platform.isIOS ? _iosInterstitial : _androidInterstitial;
}

/// Builds the ad service for Android and iOS; anything else runs without ads.
Future<AdsService> createAdsService() async {
  if (!Platform.isAndroid && !Platform.isIOS) return NoOpAdsService();

  final service = MobileAdsService();
  await service.initialize();
  return service;
}

/// Serves the home banner and an interstitial every few rounds.
class MobileAdsService implements AdsService {
  MobileAdsService();

  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;

  @override
  bool enabled = true;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _preloadInterstitial();
  }

  @override
  Widget bannerSlot() => const _BannerSlot();

  @override
  void onRoundCompleted(int roundsCompleted) {
    if (!enabled) return;
    if (!isInterstitialDue(roundsCompleted)) return;

    final ad = _interstitial;
    if (ad == null) {
      // Nothing ready: fetch one so the next boundary is covered rather than
      // interrupting the user with a spinner now.
      _preloadInterstitial();
      return;
    }

    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AdsService: interstitial failed to show ($error)');
        ad.dispose();
        _preloadInterstitial();
      },
    );
    ad.show();
  }

  void _preloadInterstitial() {
    if (!enabled || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;

    InterstitialAd.load(
      adUnitId: AdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('AdsService: interstitial failed to load ($error)');
        },
      ),
    );
  }

  @override
  Future<void> dispose() async {
    _interstitial?.dispose();
    _interstitial = null;
  }
}

/// Loads an adaptive banner and collapses to nothing until it is ready.
class _BannerSlot extends StatefulWidget {
  const _BannerSlot();

  @override
  State<_BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<_BannerSlot> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_banner == null) _load();
  }

  Future<void> _load() async {
    final width = MediaQuery.sizeOf(context).width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;

    final banner = BannerAd(
      adUnitId: AdUnits.banner,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdsService: banner failed to load ($error)');
          ad.dispose();
          if (mounted) setState(() => _banner = null);
        },
      ),
    );

    setState(() => _banner = banner);
    await banner.load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (banner == null || !_loaded) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: SizedBox(
        width: banner.size.width.toDouble(),
        height: banner.size.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}
