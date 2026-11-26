import '../models/backup_payload.dart';

abstract interface class BackupRepository {
  /// Reads all habits and ledger transactions in a single transaction snapshot.
  Future<BackupPayload> createBackupPayload();

  /// Serializes [createBackupPayload] to formatted UTF-8 JSON.
  Future<String> exportJsonString();

  /// Parses and validates raw JSON without modifying local storage.
  BackupPreview parseAndValidate(String rawJson);

  /// Atomically wipes existing local data and restores [payload] (Replace All).
  Future<RestoreResult> restoreReplaceAll(BackupPayload payload);
}
