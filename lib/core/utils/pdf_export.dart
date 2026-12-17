import 'package:barcode/barcode.dart';
import 'package:edu_connect/domain/entities/certificate_entity.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Shared PDF-generation helpers for everything in the app that produces a
/// downloadable document — certificates (Admin > Certificates) and report
/// exports (Admin > Reports). Each builder returns a [pw.Document]; call
/// sites hand it to [Printing.layoutPdf], which opens the OS print/share
/// sheet (Save to Files / Share / Print) — the same "download" affordance
/// on both Android and iOS without needing scoped-storage file-write code.
abstract final class PdfExport {
  static final _dateFormat = DateFormat('MMMM d, yyyy');

  static Future<void> present({
    required String fileName,
    required pw.Document document,
  }) {
    return Printing.layoutPdf(
      name: fileName,
      onLayout: (_) => document.save(),
    );
  }

  /// Routes to the real credit-card-sized ID badge for the `'ID Card'`
  /// template (with the student's photo and a scannable barcode of their
  /// admission number — see [buildStudentIdCard]) and falls back to the
  /// generic bonafide-style layout for every other certificate type, or
  /// when the matching [StudentEntity] couldn't be found (e.g. the student
  /// was later removed).
  static Future<pw.Document> buildCertificateOrIdCard({
    required CertificateEntity certificate,
    StudentEntity? student,
  }) async {
    if (certificate.type == 'ID Card' && student != null) {
      return buildStudentIdCard(student: student);
    }
    return buildCertificate(certificate);
  }

  /// A compact, CR80 credit-card-sized student ID badge: photo, name,
  /// class/section, roll & admission number, blood group (useful in an
  /// emergency), a validity date, and a Code128 barcode of the admission
  /// number so the card can be scanned by [BarcodeScannerPage] — e.g. for a
  /// future library-checkout or gate-entry flow that looks a student up by
  /// badge instead of typing their name.
  static Future<pw.Document> buildStudentIdCard({
    required StudentEntity student,
  }) async {
    pw.MemoryImage? photo;
    final photoUrl = student.photoUrl;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      try {
        final response = await http
            .get(Uri.parse(photoUrl))
            .timeout(const Duration(seconds: 8));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          photo = pw.MemoryImage(response.bodyBytes);
        }
      } catch (_) {
        // Offline, blocked by CORS, or the file is gone — the card still
        // renders fine without a photo, just with the initial fallback.
      }
    }

    final classLabel = _prettifyClassId(student.classId);
    final sectionLabel = student.sectionId.split('_').last.toUpperCase();
    final validThrough = DateTime(DateTime.now().year + 1, 3, 31);

    final doc = pw.Document();
    final cardFormat = PdfPageFormat(
      85.6 * PdfPageFormat.mm,
      54 * PdfPageFormat.mm,
      marginAll: 0,
    );

    doc.addPage(
      pw.Page(
        pageFormat: cardFormat,
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.indigo900, width: 1.5),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'EduConnect School',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.indigo900,
                      ),
                    ),
                    pw.Text(
                      'STUDENT ID',
                      style: const pw.TextStyle(
                        fontSize: 6,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Expanded(
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: 46,
                        height: 54,
                        alignment: pw.Alignment.center,
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey200,
                          borderRadius: pw.BorderRadius.circular(4),
                          image: photo == null
                              ? null
                              : pw.DecorationImage(
                                  image: photo,
                                  fit: pw.BoxFit.cover,
                                ),
                        ),
                        child: photo != null
                            ? null
                            : pw.Text(
                                student.fullName.isNotEmpty
                                    ? student.fullName[0].toUpperCase()
                                    : '?',
                                style: pw.TextStyle(
                                  fontSize: 20,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.indigo300,
                                ),
                              ),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              student.fullName,
                              maxLines: 1,
                              style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Class $classLabel-$sectionLabel',
                              style: const pw.TextStyle(fontSize: 7.5),
                            ),
                            pw.Text(
                              'Roll No: ${student.rollNumber ?? '—'}',
                              style: const pw.TextStyle(fontSize: 7.5),
                            ),
                            pw.Text(
                              'Adm No: ${student.admissionNumber}',
                              style: const pw.TextStyle(fontSize: 7.5),
                            ),
                            if (student.bloodGroup != null &&
                                student.bloodGroup!.isNotEmpty)
                              pw.Text(
                                'Blood group: ${student.bloodGroup}',
                                style: const pw.TextStyle(fontSize: 7.5),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Valid through ${DateFormat('MMM yyyy').format(validThrough)}',
                      style: const pw.TextStyle(
                        fontSize: 6,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: student.admissionNumber,
                      width: 70,
                      height: 24,
                      drawText: false,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    return doc;
  }

  /// Formats a mock id like `class_10` into `10` (mirrors the identical
  /// helper duplicated in `student_detail_screen.dart`).
  static String _prettifyClassId(String id) {
    final parts = id.split('_');
    if (parts.length < 2) return id;
    return parts.sublist(1).join(' ').toUpperCase();
  }

  static pw.Document buildCertificate(CertificateEntity certificate) {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(48),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.indigo, width: 3),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(height: 24),
                pw.Text(
                  'EduConnect School',
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 32),
                pw.Text(
                  certificate.type,
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.indigo900,
                  ),
                ),
                pw.SizedBox(height: 32),
                pw.Text(
                  'This is to certify that',
                  style: const pw.TextStyle(fontSize: 13),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  certificate.studentName,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'is a bonafide record maintained by the school as of '
                  '${_dateFormat.format(certificate.generatedAt)}.',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 56),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Certificate ID',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          certificate.id,
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Authorized signature',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.SizedBox(height: 18),
                        pw.Container(width: 120, height: 1, color: PdfColors.grey600),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    return doc;
  }

  static pw.Document buildAttendanceReport({
    required Map<String, int> counts,
    double? attendancePercentage,
  }) {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _reportHeader('Attendance Summary'),
              pw.SizedBox(height: 16),
              if (attendancePercentage != null)
                pw.Text(
                  'Overall attendance: ${attendancePercentage.toStringAsFixed(1)}%',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              pw.SizedBox(height: 16),
              _table(
                headers: const ['Status', 'Count'],
                rows: counts.entries
                    .map((e) => [e.key, e.value.toString()])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
    return doc;
  }

  static pw.Document buildFeeSummaryReport(List<FeeEntity> fees) {
    final doc = pw.Document();
    final totalBilled = fees.fold<double>(0, (sum, f) => sum + f.amount);
    final totalCollected = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _reportHeader('Fee Summary'),
          pw.SizedBox(height: 16),
          pw.Text('Total billed: Rs. ${totalBilled.toStringAsFixed(2)}'),
          pw.Text('Total collected: Rs. ${totalCollected.toStringAsFixed(2)}'),
          pw.SizedBox(height: 16),
          _table(
            headers: const ['Fee type', 'Amount', 'Paid', 'Status'],
            rows: fees
                .map(
                  (f) => [
                    f.feeType,
                    f.amount.toStringAsFixed(2),
                    f.paidAmount.toStringAsFixed(2),
                    f.status.name,
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    return doc;
  }

  static pw.Document buildAcademicReport({
    required Map<String, int> attendanceCounts,
    double? attendancePercentage,
    required List<FeeEntity> fees,
    required int certificatesGenerated,
  }) {
    final doc = pw.Document();
    final totalCollected = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _reportHeader('Academic Report'),
              pw.SizedBox(height: 16),
              pw.Text(
                'Attendance: ${attendancePercentage == null ? '—' : '${attendancePercentage.toStringAsFixed(1)}%'}',
              ),
              pw.Text('Fee collected: Rs. ${totalCollected.toStringAsFixed(2)}'),
              pw.Text('Certificates generated: $certificatesGenerated'),
              pw.SizedBox(height: 16),
              _table(
                headers: const ['Attendance status', 'Count'],
                rows: attendanceCounts.entries
                    .map((e) => [e.key, e.value.toString()])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
    return doc;
  }

  static pw.Widget _reportHeader(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'EduConnect School',
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
        ),
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          'Generated ${_dateFormat.format(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.Divider(),
      ],
    );
  }

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    if (rows.isEmpty) {
      return pw.Text('No data available.', style: const pw.TextStyle(fontSize: 11));
    }
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellAlignment: pw.Alignment.centerLeft,
    );
  }
}
