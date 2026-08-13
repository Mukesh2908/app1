/// Picks the billing implementation for the current platform.
///
/// `in_app_purchase` is only usable where `dart:io` exists; the web build
/// resolves to the stub instead.
library;

export 'purchase_stub.dart' if (dart.library.io) 'purchase_store.dart';
