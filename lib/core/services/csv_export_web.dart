/// Browser-side CSV "download" for the Flutter **web** build, via a Blob
/// URL and a synthetic `<a download>` click — the standard way to push a
/// file save from inside a web page without any server round-trip.
/// `dart:io`'s `File` and `path_provider`'s `getApplicationDocumentsDirectory()`
/// (used by the non-web path, `csv_export_stub.dart`) don't exist on the web
/// platform at all — calling them there threw at runtime, which is why
/// "Export as CSV" always failed in the deployed web app.
library;

import 'dart:js_interop';

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSAny> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

@JS('URL')
extension type _JSUrl._(JSObject _) implements JSObject {
  external static String createObjectURL(JSObject obj);
  external static void revokeObjectURL(String url);
}

extension type _JSAnchor._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

@JS('document.createElement')
external JSObject _createElement(String tagName);

/// Builds a Blob from [csvContent], creates a temporary object URL for it,
/// and clicks a hidden `<a download="fileName">` to make the browser save
/// it. Returns a short, human-readable confirmation — there is no real
/// filesystem path to show on web, just the browser's own Downloads folder.
Future<String> saveCsvExport({
  required String csvContent,
  required String fileName,
}) async {
  final parts = <JSAny>[csvContent.toJS].toJS;
  final blob = _JSBlob(parts, _BlobOptions(type: 'text/csv;charset=utf-8;'));
  final url = _JSUrl.createObjectURL(blob);

  final anchor = _createElement('a') as _JSAnchor;
  anchor.href = url;
  anchor.download = fileName;
  anchor.click();

  _JSUrl.revokeObjectURL(url);

  return 'Downloaded $fileName to your browser\'s Downloads folder';
}
