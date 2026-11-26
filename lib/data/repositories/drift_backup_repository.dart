import 'dart:convert';
import '../../domain/models/backup_payload.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/services/backup_validator.dart';
import '../database/app_database.dart';
import '../mappers/drift_mappers.dart';

class DriftBackupRepository implements BackupRepository {
  final AppDatabase _db;
  final BackupValidator _validator;
  final DateTime Function() _nowUtc;

  DriftBackupRepository(
    this._db, {
    BackupValidator validator = const BackupValidator(),
    DateTime Function()? nowUtc,
  })  : _validator = validator,
        _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  @override
  Future<BackupPayload> createBackupPayload() async {
    final snapshot = await _db.backupDao.readFullSnapshot();
    return BackupPayload(
      schemaVersion: BackupPayload.currentSchemaVersion,
      exportedAt: _nowUtc().toUtc(),
      goodHabits: snapshot.goodHabits.map((r) => r.toDomain()).toList(),
      rewardHabits: snapshot.rewardHabits.map((r) => r.toDomain()).toList(),
      transactions: snapshot.transactions.map((r) => r.toDomain()).toList(),
    );
  }

  @override
  Future<String> exportJsonString() async {
    final payload = await createBackupPayload();
    return const JsonEncoder.withIndent('  ').convert(payload.toJson());
  }

  @override
  BackupPreview parseAndValidate(String rawJson) {
    return _validator.parseAndValidate(rawJson);
  }

  @override
  Future<RestoreResult> restoreReplaceAll(BackupPayload payload) async {
    final preview = _validator.validatePayload(payload);

    await _db.backupDao.replaceAllData(
      goodHabitCompanions:
          payload.goodHabits.map((h) => h.toCompanion()).toList(),
      rewardHabitCompanions:
          payload.rewardHabits.map((h) => h.toCompanion()).toList(),
      transactionCompanions:
          payload.transactions.map((t) => t.toCompanion()).toList(),
    );

    return RestoreResult(
      goodHabitsRestored: payload.goodHabits.length,
      rewardHabitsRestored: payload.rewardHabits.length,
      transactionsRestored: payload.transactions.length,
      resultingBalanceSeconds: preview.resultingBalanceSeconds,
    );
  }
}
