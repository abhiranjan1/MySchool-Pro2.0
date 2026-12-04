import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentResult {
  const PaymentResult._({
    required this.isSuccess,
    this.paymentId,
    this.message,
  });

  factory PaymentResult.success({required String paymentId}) =>
      PaymentResult._(isSuccess: true, paymentId: paymentId);

  factory PaymentResult.failure({required String message}) =>
      PaymentResult._(isSuccess: false, message: message);

  final bool isSuccess;
  final String? paymentId;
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

  Future<PaymentResult> checkout({
    required double amountInRupees,
    required String description,
    String? contact,
    String? email,
  }) {
    final completer = Completer<PaymentResult>();
    final razorpay = Razorpay();

    void finish(PaymentResult result) {
      if (!completer.isCompleted) completer.complete(result);
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      finish(PaymentResult.success(paymentId: r.paymentId ?? ''));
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
        'key': testKeyId,
        'amount': (amountInRupees * 100).round(), // paise
        'name': 'EduConnect School Fees',
        'description': description,
        'currency': 'INR',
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
