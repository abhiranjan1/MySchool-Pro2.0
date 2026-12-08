/// Non-web CSV export — writes to the app's documents directory via
/// `path_provider`, which is the original (pre-web) "Export as CSV"
/// behavior. Used on Android/iOS, where there's no browser to push a
/// download through; the web build uses `csv_export_web.dart` instead.
library;

import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> saveCsvExport({
  required String csvContent,
  required String fileName,
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final path = '${dir.path}${Platform.pathSeparator}$fileName';
  final file = File(path);
  await file.writeAsString(csvContent);
  return 'Exported to $path';
}
