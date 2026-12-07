import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:razorpay_flutter/razorpay_flutter.dart';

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

/// Wraps Razorpay Checkout behind a single `Future`-based call so the rest
/// of the app never touches the plugin's event-emitter API directly.
///
/// ⚠️ [testKeyId] is Razorpay's own published *test* key (safe to ship,
/// processes no real money). Replace it with your own key from the
/// Razorpay Dashboard (https://dashboard.razorpay.com → Settings → API
/// Keys) before taking real payments — ideally a live key fetched from your
/// backend rather than hard-coded here, since this file ships inside the
/// app bundle.
class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  static const String testKeyId = 'rzp_test_1DP5mmOlF5G5ag';

  /// Opens Razorpay Checkout.
  ///
  /// Two modes:
  ///  - Demo / quick-test mode (the original behaviour): no [orderId],
  ///    uses the hard-coded published [testKeyId]. Razorpay's own test
  ///    cards "succeed" locally with nothing checked server-side — fine
  ///    for a demo, not for a real fee ledger.
  ///  - Server-verified mode: pass [orderId] and [keyId] from a prior
  ///    `createRazorpayOrder` Cloud Function call (see
  ///    CloudFunctionsService.createRazorpayOrder). Razorpay then returns
  ///    [PaymentResult.orderId]/[PaymentResult.signature] on success, which
  ///    the caller MUST send to `verifyRazorpayPayment` before treating the
  ///    fee as paid — this method only confirms the checkout UI completed,
  ///    not that the signature is genuine.
  Future<PaymentResult> checkout({
    required double amountInRupees,
    required String description,
    String? contact,
    String? email,
    String? orderId,
    String? keyId,
  }) {
    if (kIsWeb) {
      // razorpay_flutter wraps the native Android/iOS Razorpay SDKs and
      // registers no web platform-channel implementation. Constructing
      // Razorpay() or calling .open() on web throws an *asynchronous*
      // MissingPluginException that the try/catch below can't catch
      // (it surfaces later as an unhandled Future rejection), leaving the
      // caller's "Pay" button stuck in a loading state forever with no
      // error ever delivered. Short-circuit here with a clear, immediate
      // failure instead.
      return Future.value(
        PaymentResult.failure(
          message:
              'Online payment isn\'t available in the web app yet. '
              'Please use the EduConnect mobile app to pay fees.',
        ),
      );
    }

    final completer = Completer<PaymentResult>();
    final razorpay = Razorpay();

    void finish(PaymentResult result) {
      if (!completer.isCompleted) completer.complete(result);
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      finish(
        PaymentResult.success(
          paymentId: r.paymentId ?? '',
          orderId: r.orderId,
          signature: r.signature,
        ),
      );
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      finish(PaymentResult.failure(message: r.message ?? 'Payment failed'));
    });
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      finish(
        PaymentResult.failure(
          message: 'Opened external wallet: ${r.walletName}',
        ),
      );
    });

    try {
      razorpay.open({
        'key': keyId ?? testKeyId,
        'amount': (amountInRupees * 100).round(), // paise
        'name': 'EduConnect School Fees',
        'description': description,
        'currency': 'INR',
        if (orderId != null) 'order_id': orderId,
        if (contact != null || email != null)
          'prefill': {
            if (contact != null) 'contact': contact,
            if (email != null) 'email': email,
          },
      });
    } catch (e) {
      debugPrint('PaymentService: failed to open checkout — $e');
      finish(PaymentResult.failure(message: '$e'));
    }

    return completer.future;
  }
}
