/// Split out of `payment_service.dart` so both the native
/// (`razorpay_flutter`-backed) checkout path and the web (`checkout.js`
/// via dart:js_interop) checkout path can share one result type without
/// either of those two platform-specific files importing the other.
library;

class PaymentResult {
  const PaymentResult._({
    required this.isSuccess,
    this.paymentId,
    this.orderId,
    this.signature,
    this.message,
  });

  factory PaymentResult.success({
    required String paymentId,
    String? orderId,
    String? signature,
  }) => PaymentResult._(
    isSuccess: true,
    paymentId: paymentId,
    orderId: orderId,
    signature: signature,
  );

  factory PaymentResult.failure({required String message}) =>
      PaymentResult._(isSuccess: false, message: message);

  final bool isSuccess;
  final String? paymentId;

  /// Only set when [PaymentService.checkout] was called with an [orderId]
  /// (the real, server-verified flow) — Razorpay echoes it back on
  /// success so the caller can hand it to `verifyRazorpayPayment` along
  /// with [signature].
  final String? orderId;

  /// HMAC signature Razorpay returns alongside a server-order payment.
  /// Only present in the server-verified flow (see [orderId]).
  final String? signature;
  final String? message;
}
