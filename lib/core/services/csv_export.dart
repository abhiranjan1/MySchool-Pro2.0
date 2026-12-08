/// Single entry point for saving a generated CSV file — written to the app's
/// documents directory on Android/iOS, or pushed as a browser download on
/// web. `dart:io`'s `File` isn't available when this codebase compiles for
/// web at all, so the actual implementation is chosen per-platform at
/// compile time via this conditional export — call sites only ever import
/// *this* file. Mirrors the existing `razorpay_web_checkout.dart` pattern.
library;

export 'csv_export_stub.dart' if (dart.library.js_interop) 'csv_export_web.dart';
