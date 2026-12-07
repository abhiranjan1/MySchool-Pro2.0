/// Single entry point for the web-only Razorpay checkout path.
/// `dart:js_interop` (used by the real implementation) isn't available
/// when this codebase compiles for Android/iOS, so the actual file is
/// chosen per-platform at compile time via this conditional export —
/// `payment_service.dart` only ever imports *this* file.
library;

export 'razorpay_web_checkout_stub.dart'
    if (dart.library.js_interop) 'razorpay_web_checkout_web.dart';
