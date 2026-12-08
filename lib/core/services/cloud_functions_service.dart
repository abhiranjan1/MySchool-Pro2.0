import 'package:cloud_functions/cloud_functions.dart';
import 'package:edu_connect/core/widgets/global_loader.dart';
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
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'createRazorpayOrder',
        );
        return callable.call<Map<String, dynamic>>({
          'feeId': feeId,
          'amountInRupees': amountInRupees,
        });
      }, message: 'Starting payment…');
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
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'verifyRazorpayPayment',
        );
        return callable.call<Map<String, dynamic>>({
          'feeId': feeId,
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        });
      }, message: 'Verifying payment…');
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
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'markAttendanceByQr',
        );
        return callable.call<Map<String, dynamic>>({
          'sessionId': sessionId,
        });
      }, message: 'Marking attendance…');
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
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'askHomeworkHelper',
        );
        return callable.call<Map<String, dynamic>>({
          'homeworkId': homeworkId,
          'question': question,
        });
      }, message: 'Asking homework helper…');
      return response.data['answer'] as String? ?? '';
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: askHomeworkHelper failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'The homework helper could not answer that just now.',
      );
    }
  }

  /// Creates a school's first Admin login (see
  /// functions/src/schoolAdmin.ts): until this existed, the Super Admin's
  /// "Add School" screen only ever wrote a `schools/{id}` document — there
  /// was no way for anyone to actually log into a newly added school.
  /// Only callable while signed in as Super Admin; the function itself
  /// re-checks this server-side.
  Future<String> createSchoolAdmin({
    required String schoolId,
    required String schoolName,
    required String adminName,
    required String adminEmail,
    required String adminPassword,
    String? adminPhone,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Creating a school login needs a configured Firebase project.',
      );
    }
    try {
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'createSchoolAdmin',
        );
        return callable.call<Map<String, dynamic>>({
          'schoolId': schoolId,
          'schoolName': schoolName,
          'adminName': adminName,
          'adminEmail': adminEmail,
          'adminPassword': adminPassword,
          if (adminPhone != null && adminPhone.isNotEmpty)
            'adminPhone': adminPhone,
          'sendSms': true,
        });
      }, message: 'Creating school login…');
      return response.data['email'] as String? ?? adminEmail;
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: createSchoolAdmin failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Could not create the admin login for this school.',
      );
    }
  }

  /// Creates a login for a student/parent/teacher/staff member within the
  /// CALLER's own school (see functions/src/schoolUser.ts) — the
  /// school-level counterpart to [createSchoolAdmin]. Until this existed,
  /// admitting a student or hiring a teacher through this app only ever
  /// wrote a domain record with a fake placeholder userId; nobody admitted
  /// this way could actually sign in.
  Future<String> createSchoolUser({
    required String role,
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Creating a login needs a configured Firebase project.',
      );
    }
    try {
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'createSchoolUser',
        );
        return callable.call<Map<String, dynamic>>({
          'role': role,
          'name': name,
          'email': email,
          'password': password,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          'sendSms': true,
        });
      }, message: 'Creating login…');
      return response.data['uid'] as String;
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: createSchoolUser failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Could not create this login.',
      );
    }
  }

  /// Resets another user's login password (see
  /// functions/src/userManagement.ts) — admin-only, scoped to the caller's
  /// own school. Pass [newPassword] to set a specific one, or leave it null
  /// to have the server generate a random one; either way the new password
  /// is returned so the admin can relay it even if SMS isn't configured.
  Future<String> resetUserPassword({
    required String uid,
    String? newPassword,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Resetting a password needs a configured Firebase project.',
      );
    }
    try {
      final response = await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'resetUserPassword',
        );
        return callable.call<Map<String, dynamic>>({
          'uid': uid,
          if (newPassword != null && newPassword.isNotEmpty)
            'newPassword': newPassword,
          'sendSms': true,
        });
      }, message: 'Resetting password…');
      return response.data['newPassword'] as String;
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: resetUserPassword failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Could not reset this login\'s password.',
      );
    }
  }

  /// Enables or disables a login (see functions/src/userManagement.ts) —
  /// admin-only, scoped to the caller's own school. A disabled account is
  /// rejected by Firebase Auth itself at sign-in, not just hidden in the UI.
  Future<void> setUserDisabled({
    required String uid,
    required bool disabled,
  }) async {
    if (!isAvailable) {
      throw const CloudFunctionsUnavailable(
        'Changing login status needs a configured Firebase project.',
      );
    }
    try {
      await GlobalLoader.run(() {
        final callable = FirebaseFunctions.instance.httpsCallable(
          'setUserDisabled',
        );
        return callable.call<Map<String, dynamic>>({
          'uid': uid,
          'disabled': disabled,
        });
      }, message: 'Updating login status…');
    } on FirebaseFunctionsException catch (e) {
      debugPrint('CloudFunctionsService: setUserDisabled failed — $e');
      throw CloudFunctionsUnavailable(
        e.message ?? 'Could not update this login\'s status.',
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
