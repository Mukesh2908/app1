/// Picks the ad implementation for the current platform.
///
/// `google_mobile_ads` reaches for `dart:io`, so it can only be imported where
/// that library exists; the web build resolves to the stub instead.
library;

export 'ads_stub.dart' if (dart.library.io) 'ads_mobile.dart';
