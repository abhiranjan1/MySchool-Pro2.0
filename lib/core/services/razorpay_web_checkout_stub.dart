/// Non-web platforms never hit this path — [PaymentService.checkout]
/// already uses the real `razorpay_flutter` plugin there. This stub only
/// exists so `razorpay_web_checkout.dart`'s conditional import always
/// resolves to *something* compilable on every platform.
library;

import 'payment_result.dart';

Future<PaymentResult> openRazorpayWebCheckout({
  required String keyId,
  required int amountPaise,
  required String name,
  required String description,
  String? orderId,
  String? contact,
  String? email,
}) async {
  return PaymentResult.failure(
    message: 'Web checkout is only available when running as a web app.',
  );
}
