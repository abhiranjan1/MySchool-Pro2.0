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

  /// Verifies the scanned QR session server-side and marks the CALLING
  /// student present (see functions/src/attendance.ts) — a student can
  /// never claim attendance for anyone but themselves this way.
  Future<String> markAttendanceByQr({required String sessionId}) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'QR attendance needs a configured Firebase project.',
      );
    }
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'markAttendanceByQr',
      );
      final response = await callable.call<Map<String, dynamic>>({
        'sessionId': sessionId,
      });
      return response.data['date'] as String? ?? '';
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: markAttendanceByQr failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Could not mark attendance from this QR code.',
      );
    }
  }

  /// Asks the AI homework helper a question about a specific homework item
  /// (see functions/src/homeworkHelper.ts for the guardrails: it explains
  /// and gives worked examples, it does not hand over the graded answer).
  Future<String> askHomeworkHelper({
    required String homeworkId,
    required String question,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'The homework helper needs a configured Firebase project.',
      );
    }
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'askHomeworkHelper',
      );
      final response = await callable.call<Map<String, dynamic>>({
        'homeworkId': homeworkId,
        'question': question,
      });
      return response.data['answer'] as String? ?? '';
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: askHomeworkHelper failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'The homework helper could not answer that just now.',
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
