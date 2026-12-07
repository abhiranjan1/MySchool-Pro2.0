import 'dart:async';

import 'package:edu_connect/core/services/attendance_qr_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Shown from [TakeAttendanceScreen]'s "Scan-in QR" button. Creates a
/// short-lived [AttendanceSession] on open, renders it as a QR code for
/// students to scan with their own phone, and lets the teacher end it
/// early. The actual attendance write only ever happens inside
/// functions/src/attendance.ts once a student scans — this dialog itself
/// writes nothing attendance-related.
Future<void> showAttendanceQrDialog({
  required BuildContext context,
  required String schoolId,
  required String classId,
  required String sectionId,
  required String createdBy,
}) {
  return showDialog(
    context: context,
    builder: (_) => AttendanceQrDialog(
      schoolId: schoolId,
      classId: classId,
      sectionId: sectionId,
      createdBy: createdBy,
    ),
  );
}

class AttendanceQrDialog extends StatefulWidget {
  const AttendanceQrDialog({
    super.key,
    required this.schoolId,
    required this.classId,
    required this.sectionId,
    required this.createdBy,
  });

  final String schoolId;
  final String classId;
  final String sectionId;
  final String createdBy;

  @override
  State<AttendanceQrDialog> createState() => _AttendanceQrDialogState();
}

class _AttendanceQrDialogState extends State<AttendanceQrDialog> {
  AttendanceSession? _session;
  bool _loading = true;
  String? _error;
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _create();
  }

  Future<void> _create() async {
    if (!AttendanceQrService.instance.isAvailable) {
      setState(() {
        _loading = false;
        _error = 'QR attendance needs a configured Firebase project — '
            'see docs/FIREBASE_GO_LIVE.md.';
      });
      return;
    }
    final session = await AttendanceQrService.instance.createSession(
      schoolId: widget.schoolId,
      classId: widget.classId,
      sectionId: widget.sectionId,
      createdBy: widget.createdBy,
    );
    if (!mounted) return;
    if (session == null) {
      setState(() {
        _loading = false;
        _error = 'Could not start a session — check your connection and try again.';
      });
      return;
    }
    setState(() {
      _session = session;
      _loading = false;
      _remaining = session.expiresAt.difference(DateTime.now());
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final remaining = session.expiresAt.difference(DateTime.now());
      setState(() => _remaining = remaining);
      if (remaining <= Duration.zero) {
        _ticker?.cancel();
      }
    });
  }

  Future<void> _closeNow() async {
    final session = _session;
    if (session != null) {
      await AttendanceQrService.instance.closeSession(session.id);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Scan-in QR code'),
      content: SizedBox(
        width: 280,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(_error!, style: const TextStyle(color: AppColors.error)),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Have each student open their app and scan this to mark '
                        'themselves present.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: _session!.id,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _remaining > Duration.zero
                            ? 'Expires in ${_remaining.inMinutes}:${(_remaining.inSeconds % 60).toString().padLeft(2, '0')}'
                            : 'Expired — close and generate a new one.',
                        style: TextStyle(
                          color: _remaining > Duration.zero
                              ? Theme.of(context).textTheme.bodySmall?.color
                              : AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        TextButton(
          onPressed: _closeNow,
          child: const Text('Close session'),
        ),
      ],
    );
  }
}
