import 'package:edu_connect/core/services/attendance_qr_service.dart';
import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Student-facing camera scanner for the teacher's attendance QR code.
/// Pushed from [StudentAttendanceScreen]. Submits whatever string the
/// camera reads straight to [AttendanceQrService.redeemSession] — all the
/// real validation (session live? right class? not already scanned
/// twice?) happens server-side in functions/src/attendance.ts, never here.
class AttendanceQrScanScreen extends StatefulWidget {
  const AttendanceQrScanScreen({super.key});

  @override
  State<AttendanceQrScanScreen> createState() => _AttendanceQrScanScreenState();
}

class _AttendanceQrScanScreenState extends State<AttendanceQrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _submitting = false;
  String? _resultMessage;
  bool _resultIsError = false;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_submitting) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final value = barcodes.first.rawValue;
    if (value == null || value.isEmpty) return;

    setState(() {
      _submitting = true;
      _resultMessage = null;
    });
    await _controller.stop();

    try {
      final date = await AttendanceQrService.instance.redeemSession(value);
      if (!mounted) return;
      setState(() {
        _resultMessage = 'Marked present for $date';
        _resultIsError = false;
      });
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      setState(() {
        _resultMessage = e.message;
        _resultIsError = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resultMessage = 'Could not mark attendance — try again.';
        _resultIsError = true;
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _retry() async {
    setState(() => _resultMessage = null);
    await _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan to mark attendance')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          // Simple viewfinder frame — purely visual, detection runs over
          // the whole camera preview regardless.
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          if (_submitting)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_resultMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 32,
              child: Card(
                color: _resultIsError ? AppColors.error : AppColors.success,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _resultMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      if (_resultIsError)
                        OutlinedButton(
                          onPressed: _retry,
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                          child: const Text('Scan again'),
                        )
                      else
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Done'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
