import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_rewarder/core/errors/domain_exceptions.dart';
import 'package:habit_rewarder/data/database/app_database.dart';
import 'package:habit_rewarder/data/repositories/drift_backup_repository.dart';
import 'package:habit_rewarder/data/repositories/drift_habit_repository.dart';
import 'package:habit_rewarder/data/repositories/drift_ledger_repository.dart';
import 'package:habit_rewarder/data/repositories/drift_timer_repository.dart';
import 'package:habit_rewarder/domain/models/ledger_transaction.dart';
import 'package:habit_rewarder/domain/services/reward_balance_engine.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late AppDatabase db;
  late DateTime fakeNowUtc;
  late DriftHabitRepository habitRepo;
  late DriftLedgerRepository ledgerRepo;
  late DriftTimerRepository timerRepo;
  late DriftBackupRepository backupRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeNowUtc = DateTime.utc(2026, 11, 24, 10, 0, 0);
    habitRepo = DriftHabitRepository(db, nowUtc: () => fakeNowUtc);
    ledgerRepo = DriftLedgerRepository(
      db,
      const RewardBalanceEngine(),
      nowUtc: () => fakeNowUtc,
    );
    timerRepo = DriftTimerRepository(
      db,
      ledgerRepo,
      nowUtc: () => fakeNowUtc,
    );
    backupRepo = DriftBackupRepository(db, nowUtc: () => fakeNowUtc);
  });

  tearDown(() async {
    await db.close();
  });

  test('earn, overdraft spend into negative, and undo update balance', () async {
    final good = await habitRepo.createGoodHabit(
      name: 'Coding',
      iconKey: 'code',
      colorValue: 0xFF1565C0,
      ratioNumerator: 20,
      ratioDenominator: 60,
    );
    final reward = await habitRepo.createRewardHabit(
      name: 'YouTube',
      iconKey: 'tv',
      colorValue: 0xFFC62828,
    );

    // Log 60 mins of Coding -> +20 mins (+1200s)
    final earnTx = await ledgerRepo.logGoodHabit(
      goodHabitId: good.id,
      loggedSeconds: 3600,
    );
    expect(earnTx.balanceDeltaSeconds, 1200);
    expect(await ledgerRepo.watchRewardBalanceSeconds().first, 1200);

    // Spend 30 mins of YouTube (default 1.0x) -> -1800s -> Balance = -600s
    final spendTx = await ledgerRepo.logRewardHabit(
      rewardHabitId: reward.id,
      loggedSeconds: 1800,
    );
    expect(spendTx.balanceDeltaSeconds, -1800);
    expect(await ledgerRepo.watchRewardBalanceSeconds().first, -600);

    // Undo the spend -> balance returns to +1200s, transaction kept for audit
    final undone = await ledgerRepo.undoTransaction(spendTx.id);
    expect(undone.isUndone, isTrue);
    expect(await ledgerRepo.watchRewardBalanceSeconds().first, 1200);

    final history = await ledgerRepo.watchTransactions().first;
    expect(history.length, 2);

    expect(
      () => ledgerRepo.undoTransaction(spendTx.id),
      throwsA(isA<TransactionAlreadyUndoneException>()),
    );
  });

  test('live timer persists across pause/resume and logs elapsed seconds', () async {
    final good = await habitRepo.createGoodHabit(
      name: 'Reading',
      iconKey: 'book',
      colorValue: 0xFF2E7D32,
      ratioNumerator: 30,
      ratioDenominator: 60,
    );

    await timerRepo.startTimer(type: TransactionType.earn, habitId: good.id);

    // Advance 10 mins, pause
    fakeNowUtc = fakeNowUtc.add(const Duration(minutes: 10));
    final paused = await timerRepo.pauseTimer();
    expect(paused.accumulatedSeconds, 600);
    expect(paused.isPaused, isTrue);

    // Advance 1 hour while paused -> accumulated stays 600s
    fakeNowUtc = fakeNowUtc.add(const Duration(hours: 1));
    await timerRepo.resumeTimer();

    // Advance another 10 mins -> total 20 mins (1200s) -> +600s earned
    fakeNowUtc = fakeNowUtc.add(const Duration(minutes: 10));
    final tx = await timerRepo.finishAndLogTimer(note: 'Timer session');

    expect(tx.loggedSeconds, 1200);
    expect(tx.balanceDeltaSeconds, 600);
    expect(await timerRepo.getActiveTimer(), isNull);
  });

  test('Android JSON export restores identically into fresh iOS database', () async {
    final good = await habitRepo.createGoodHabit(
      name: 'Running',
      iconKey: 'run',
      colorValue: 0xFF2E7D32,
      ratioNumerator: 15,
      ratioDenominator: 30,
    );
    await ledgerRepo.logGoodHabit(goodHabitId: good.id, loggedSeconds: 1800);

    final jsonBackup = await backupRepo.exportJsonString();

    // Simulate fresh destination device DB with pre-existing dummy habit
    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(targetDb.close);
    final targetHabitRepo = DriftHabitRepository(targetDb);
    final targetLedgerRepo = DriftLedgerRepository(
      targetDb,
      const RewardBalanceEngine(),
    );
    final targetBackupRepo = DriftBackupRepository(targetDb);

    await targetHabitRepo.createGoodHabit(
      name: 'Old Habit To Replace',
      iconKey: 'work',
      colorValue: 0xFF455A64,
      ratioNumerator: 1,
      ratioDenominator: 1,
    );

    final preview = targetBackupRepo.parseAndValidate(jsonBackup);
    final result = await targetBackupRepo.restoreReplaceAll(preview.payload);

    expect(result.goodHabitsRestored, 1);
    expect(result.transactionsRestored, 1);
    expect(result.resultingBalanceSeconds, 900);

    final restoredHabits = await targetHabitRepo.watchGoodHabits().first;
    expect(restoredHabits.single.name, 'Running');
    expect(await targetLedgerRepo.watchRewardBalanceSeconds().first, 900);
  });
}
