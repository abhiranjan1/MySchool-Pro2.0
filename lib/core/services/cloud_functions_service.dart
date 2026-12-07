import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Thin wrapper around the `functions/` Cloud Functions callables used for
/// server-verified Razorpay payments (see functions/src/payments.ts for the
/// full rationale: the client alone can never be trusted to decide a fee
/// was paid).
///
/// Every method here is demo/no-Firebase-safe: it throws
/// [CloudFunctionsUnavailable] rather than a raw platform exception, so
/// call sites can show one consistent "needs a configured Firebase
/// project" message instead of a different error per failure mode.
class CloudFunctionsUnavailable implements Exception {
  const CloudFunctionsUnavailable(this.message);
  final String message;
  @override
  String toString() => message;
}

class CloudFunctionsService {
  CloudFunctionsService._();
  static final CloudFunctionsService instance = CloudFunctionsService._();

  bool get isAvailable => Firebase.apps.isNotEmpty;

  Future<CreateOrderResult> createRazorpayOrder({
    required String feeId,
    required double amountInRupees,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Online payment needs a configured Firebase project.',
      );
    }
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'createRazorpayOrder',
      );
      final response = await callable.call<Map<String, dynamic>>({
        'feeId': feeId,
        'amountInRupees': amountInRupees,
      });
      final data = response.data;
      return CreateOrderResult(
        orderId: data['orderId'] as String,
        amountInPaise: data['amountInPaise'] as int,
        currency: data['currency'] as String,
        keyId: data['keyId'] as String,
      );
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: createRazorpayOrder failed — $e');
      throw CloudFunctionsUnavailable(e.message ?? 'Could not start payment.');
    }
  }

  Future<String> verifyRazorpayPayment({
    required String feeId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Online payment needs a configured Firebase project.',
      );
    }
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'verifyRazorpayPayment',
      );
      final response = await callable.call<Map<String, dynamic>>({
        'feeId': feeId,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      });
      return response.data['status'] as String? ?? 'paid';
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: verifyRazorpayPayment failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Payment could not be verified — no charge was recorded.',
      );
    }
  }
}

class CreateOrderResult {
  const CreateOrderResult({
    required this.orderId,
    required this.amountInPaise,
    required this.currency,
    required this.keyId,
  });

  final String orderId;
  final int amountInPaise;
  final String currency;
  final String keyId;
}
