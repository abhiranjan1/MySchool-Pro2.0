import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Generic full-screen barcode/QR scanner. Pops with the first decoded
/// string once something is found — the caller decides what that string
/// means (an ISBN to fill into a form field, a code to look a book up by,
/// etc). Pops with null if the person backs out without scanning anything.
///
/// Distinct from AttendanceQrScanScreen, which is dedicated to the
/// attendance flow and submits straight to a Cloud Function instead of
/// returning a value — this one is the general-purpose version, first used
/// for the library's "scan a book's barcode" flows (cataloging a new book,
/// finding a book to issue), which previously didn't exist even though the
/// librarian dashboard already advertised "Scan barcode to process".
class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({
    super.key,
    this.title = 'Scan barcode',
    this.instructions = 'Point the camera at the barcode',
  });

  final String title;
  final String instructions;

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final value = barcodes.first.rawValue;
    if (value == null || value.isEmpty) return;
    _handled = true;
    Navigator.of(context).pop(value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          // Purely visual viewfinder — detection runs over the whole
          // camera preview regardless of where this frame is drawn.
          Center(
            child: Container(
              width: 280,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: Text(
              widget.instructions,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 6, color: Colors.black)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
