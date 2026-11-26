import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database/app_database.dart';
import '../data/platform/backup_file_service.dart';
import '../data/repositories/drift_backup_repository.dart';
import '../data/repositories/drift_habit_repository.dart';
import '../data/repositories/drift_ledger_repository.dart';
import '../data/repositories/drift_timer_repository.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/repositories/habit_repository.dart';
import '../domain/repositories/ledger_repository.dart';
import '../domain/repositories/timer_repository.dart';
import '../domain/services/backup_validator.dart';
import '../domain/services/reward_balance_engine.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final rewardBalanceEngineProvider = Provider<RewardBalanceEngine>((ref) {
  return const RewardBalanceEngine();
});

final backupValidatorProvider = Provider<BackupValidator>((ref) {
  return const BackupValidator();
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return DriftHabitRepository(ref.watch(appDatabaseProvider));
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  return DriftLedgerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(rewardBalanceEngineProvider),
  );
});

final timerRepositoryProvider = Provider<TimerRepository>((ref) {
  return DriftTimerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(ledgerRepositoryProvider),
  );
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return DriftBackupRepository(
    ref.watch(appDatabaseProvider),
    validator: ref.watch(backupValidatorProvider),
  );
});

final backupFileServiceProvider = Provider<BackupFileService>((ref) {
  return const BackupFileService();
});
