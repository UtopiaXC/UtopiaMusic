import 'package:flutter/services.dart';

enum FileExportStatus { saved, cancelled, permissionDenied, error }

class FileExportResult {
  final FileExportStatus status;
  final String? path;
  final String? message;

  const FileExportResult({required this.status, this.path, this.message});

  bool get isSaved => status == FileExportStatus.saved;
  bool get isCancelled => status == FileExportStatus.cancelled;
}

/// Cross-platform native file saving bridge for exporting log files.
///
/// - Windows: `IFileSaveDialog`
/// - macOS: `NSSavePanel`
/// - Linux: `GtkFileChooserDialog` (Save)
/// - Android: dynamic legacy storage permission check (API <= 28) + SAF
///   `ACTION_CREATE_DOCUMENT`
/// - iOS: saves into `Documents/Logs` exposed in the Files app
class FileExportService {
  FileExportService._();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia.music/file_export',
  );

  static Future<FileExportResult> saveLogFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    try {
      final raw = await _channel.invokeMethod<dynamic>('saveFile', {
        'fileName': fileName,
        'mimeType': 'text/plain',
        'bytes': bytes,
      });
      if (raw is Map) {
        final statusStr = raw['status']?.toString() ?? 'error';
        final path = raw['path']?.toString();
        final message = raw['message']?.toString();
        final status = switch (statusStr) {
          'saved' => FileExportStatus.saved,
          'cancelled' => FileExportStatus.cancelled,
          'permission_denied' => FileExportStatus.permissionDenied,
          _ => FileExportStatus.error,
        };
        return FileExportResult(status: status, path: path, message: message);
      }
      return const FileExportResult(
        status: FileExportStatus.error,
        message: 'Unexpected response from platform',
      );
    } on PlatformException catch (e) {
      return FileExportResult(
        status: FileExportStatus.error,
        message: e.message ?? e.code,
      );
    } catch (e) {
      return FileExportResult(
        status: FileExportStatus.error,
        message: e.toString(),
      );
    }
  }
}
