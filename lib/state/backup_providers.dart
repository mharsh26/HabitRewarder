import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/domain_exceptions.dart';
import '../domain/models/backup_payload.dart';
import 'database_providers.dart';

sealed class BackupState {
  const BackupState();
}

final class BackupIdle extends BackupState {
  const BackupIdle();
}

final class BackupBusy extends BackupState {
  final String label;
  const BackupBusy(this.label);
}

final class BackupPreviewReady extends BackupState {
  final BackupPreview preview;
  const BackupPreviewReady(this.preview);
}

final class BackupRestored extends BackupState {
  final RestoreResult result;
  const BackupRestored(this.result);
}

final class BackupError extends BackupState {
  final String message;
  const BackupError(this.message);
}

final backupControllerProvider =
    NotifierProvider<BackupController, BackupState>(BackupController.new);

class BackupController extends Notifier<BackupState> {
  @override
  BackupState build() => const BackupIdle();

  Future<bool> exportAndShareBackup({Rect? sharePositionOrigin}) async {
    state = const BackupBusy('Generating JSON backup...');
    try {
      final repo = ref.read(backupRepositoryProvider);
      final fileService = ref.read(backupFileServiceProvider);
      final payload = await repo.createBackupPayload();
      final jsonString = await repo.exportJsonString();
      await fileService.shareBackupJson(
        jsonString,
        exportedAtUtc: payload.exportedAt,
        sharePositionOrigin: sharePositionOrigin,
      );
      state = const BackupIdle();
      return true;
    } on Object catch (e) {
      state = BackupError(_friendlyMessage(e));
      return false;
    }
  }

  /// Opens file picker and validates JSON structure without modifying SQLite.
  /// Returns `true` if a valid backup preview is ready for confirmation.
  Future<bool> pickAndInspectBackup() async {
    state = const BackupBusy('Validating backup file...');
    try {
      final fileService = ref.read(backupFileServiceProvider);
      final rawJson = await fileService.pickBackupJsonString();
      if (rawJson == null) {
        state = const BackupIdle();
        return false;
      }
      final preview =
          ref.read(backupRepositoryProvider).parseAndValidate(rawJson);
      state = BackupPreviewReady(preview);
      return true;
    } on Object catch (e) {
      state = BackupError(_friendlyMessage(e));
      return false;
    }
  }

  Future<RestoreResult?> confirmReplaceAllRestore() async {
    final current = state;
    if (current is! BackupPreviewReady) return null;

    state = const BackupBusy('Restoring backup...');
    try {
      final result = await ref
          .read(backupRepositoryProvider)
          .restoreReplaceAll(current.preview.payload);
      state = BackupRestored(result);
      return result;
    } on Object catch (e) {
      state = BackupError(_friendlyMessage(e));
      return null;
    }
  }

  void resetState() {
    state = const BackupIdle();
  }

  String _friendlyMessage(Object error) {
    if (error is DomainException) return error.message;
    return error.toString();
  }
}
