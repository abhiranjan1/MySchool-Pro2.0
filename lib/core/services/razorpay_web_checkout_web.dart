/// Real Razorpay checkout for the Flutter **web** build, via the
/// `checkout.js` widget Razorpay itself ships (loaded as a `<script>` tag
/// in web/index.html) and `dart:js_interop`. `razorpay_flutter` only wraps
/// the native Android/iOS SDKs and has no web implementation at all, so
/// without this file, paying fees in the web app was never possible.
library;

import 'dart:async';
import 'dart:js_interop';

import 'payment_result.dart';

@JS('Razorpay')
extension type _RazorpayInstance._(JSObject _) implements JSObject {
  external factory _RazorpayInstance(_RazorpayOptions options);
  external void open();
}

/// A plain JS object literal — `checkout.js`'s constructor options.
extension type _RazorpayOptions._(JSObject _) implements JSObject {
  external factory _RazorpayOptions({
    required String key,
    required int amount,
    required String name,
    required String description,
    required String currency,
    String? order_id,
    JSFunction? handler,
    _RazorpayPrefill? prefill,
    _RazorpayModal? modal,
  });
}

extension type _RazorpayPrefill._(JSObject _) implements JSObject {
  external factory _RazorpayPrefill({String? contact, String? email});
}

extension type _RazorpayModal._(JSObject _) implements JSObject {
  external factory _RazorpayModal({JSFunction? ondismiss});
}

/// The object `checkout.js` hands the success `handler` callback.
extension type _RazorpaySuccessResponse._(JSObject _) implements JSObject {
  @JS('razorpay_payment_id')
  external String get paymentId;

  @JS('razorpay_order_id')
  external String? get orderId;

  @JS('razorpay_signature')
  external String? get signature;
}

Future<PaymentResult> openRazorpayWebCheckout({
  required String keyId,
  required int amountPaise,
  required String name,
  required String description,
  String? orderId,
  String? contact,
  String? email,
}) {
  final completer = Completer<PaymentResult>();

  void complete(PaymentResult result) {
    if (!completer.isCompleted) completer.complete(result);
  }

  void handleSuccess(_RazorpaySuccessResponse response) {
    complete(
      PaymentResult.success(
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
      ),
    );
  }

  void handleDismiss() {
    complete(PaymentResult.failure(message: 'Payment was cancelled.'));
  }

  try {
    final options = _RazorpayOptions(
      key: keyId,
      amount: amountPaise,
      name: name,
      description: description,
      currency: 'INR',
      order_id: orderId,
      handler: handleSuccess.toJS,
      prefill: (contact != null || email != null)
          ? _RazorpayPrefill(contact: contact, email: email)
          : null,
      modal: _RazorpayModal(ondismiss: handleDismiss.toJS),
    );
    _RazorpayInstance(options).open();
  } catch (e) {
    complete(
      PaymentResult.failure(message: 'Could not open web checkout: $e'),
    );
  }

  return completer.future;
}
