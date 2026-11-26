import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';

/// Handles cross-platform `.json` backup export and import file picking on Android and iOS.
class BackupFileService {
  const BackupFileService();

  /// Opens the native save dialog to write [jsonContent] as a UTF-8 `.json` file.
  Future<bool> shareBackupJson(
    String jsonContent, {
    DateTime? exportedAtUtc,
    Rect? sharePositionOrigin,
  }) async {
    final ts = (exportedAtUtc ?? DateTime.now().toUtc())
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = 'habit_rewarder_backup_$ts.json';
    final savedUri = await FilePicker.saveFile(
      dialogTitle: 'Export HabitRewarder Backup',
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(jsonContent)),
      mimeType: 'application/json',
    );
    return savedUri != null;
  }

  /// Opens the platform file picker for `.json` files and returns the UTF-8 contents,
  /// or `null` if the user cancelled selection.
  Future<String?> pickBackupJsonString() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) {
      return null;
    }

    final bytes = await files.single.readAsBytes();
    return utf8.decode(bytes);
  }
}
