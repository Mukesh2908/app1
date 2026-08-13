import 'ads_service.dart';

/// Platforms without an ad SDK (web) get a service that does nothing.
Future<AdsService> createAdsService() async => NoOpAdsService();
