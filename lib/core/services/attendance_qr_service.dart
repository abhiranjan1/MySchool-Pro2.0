import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'cloud_functions_service.dart';

/// A short-lived "this QR code is live" marker a teacher creates and a
/// student scans. It deliberately carries no attendance decision of its
/// own — [CloudFunctionsService.markAttendanceByQr] (functions/src/
/// attendance.ts) is what actually writes the attendance record, after
/// re-checking the session is live and the scanning student really
/// belongs to that class. See firebase/firestore.rules for why a direct
/// client write to `attendance` was never an option here.
class AttendanceSession {
  const AttendanceSession({
    required this.id,
    required this.expiresAt,
    required this.active,
  });

  final String id;
  final DateTime expiresAt;
  final bool active;

  bool get isLive => active && expiresAt.isAfter(DateTime.now());
}

class AttendanceQrService {
  AttendanceQrService._();
  static final AttendanceQrService instance = AttendanceQrService._();

  static const Duration sessionLifetime = Duration(minutes: 10);

  bool get isAvailable => Firebase.apps.isNotEmpty;

  /// Opens a new scan-in window for one class/section. Returns the new
  /// session's id (this is exactly what gets encoded into the QR code) —
  /// or null if Firebase isn't configured (demo mode has no server to
  /// verify a scan against, so QR attendance is a real-Firebase-only
  /// feature, same as Storage uploads and server-verified payments).
  Future<AttendanceSession?> createSession({
    required String schoolId,
    required String classId,
    required String sectionId,
    required String createdBy,
  }) async {
    if (!isAvailable) return null;
    try {
      final now = DateTime.now();
      final expiresAt = now.add(sessionLifetime);
      final docRef = FirebaseFirestore.instance.collection('attendance_sessions').doc();
      await docRef.set({
        'schoolId': schoolId,
        'classId': classId,
        'sectionId': sectionId,
        'date': Timestamp.fromDate(DateTime(now.year, now.month, now.day)),
        'createdBy': createdBy,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(expiresAt),
        'active': true,
      });
      return AttendanceSession(id: docRef.id, expiresAt: expiresAt, active: true);
    } catch (e) {
      debugPrint('AttendanceQrService: createSession failed — $e');
      return null;
    }
  }

  /// Lets a teacher end a session early (e.g. once the whole class has
  /// scanned in) so the QR code can't be reused later in the period.
  Future<void> closeSession(String sessionId) async {
    if (!isAvailable) return;
    try {
      await FirebaseFirestore.instance
          .collection('attendance_sessions')
          .doc(sessionId)
          .set({'active': false}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('AttendanceQrService: closeSession failed — $e');
    }
  }

  /// Student side: submits a scanned sessionId to the server for
  /// verification. Throws [CloudFunctionsUnavailable] on any failure
  /// (expired/foreign/unknown session, no Firebase, etc.) with a message
  /// safe to show directly in a snackbar.
  Future<String> redeemSession(String sessionId) {
    return CloudFunctionsService.instance.markAttendanceByQr(sessionId: sessionId);
  }
}
