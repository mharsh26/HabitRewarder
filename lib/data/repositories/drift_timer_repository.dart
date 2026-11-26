import 'package:drift/drift.dart';
import '../../core/errors/domain_exceptions.dart';
import '../../domain/models/active_timer.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../domain/repositories/ledger_repository.dart';
import '../../domain/repositories/timer_repository.dart';
import '../database/app_database.dart';
import '../mappers/drift_mappers.dart';

class DriftTimerRepository implements TimerRepository {
  final AppDatabase _db;
  final LedgerRepository _ledgerRepository;
  final DateTime Function() _nowUtc;

  DriftTimerRepository(
    this._db,
    this._ledgerRepository, {
    DateTime Function()? nowUtc,
  }) : _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  @override
  Stream<ActiveTimer?> watchActiveTimer() {
    return _db.timersDao
        .watchActiveTimer()
        .map((row) => row?.toDomain());
  }

  @override
  Future<ActiveTimer?> getActiveTimer() async {
    final row = await _db.timersDao.getActiveTimer();
    return row?.toDomain();
  }

  @override
  Future<ActiveTimer> startTimer({
    required TransactionType type,
    required String habitId,
    bool replaceExisting = false,
  }) {
    return _db.transaction(() async {
      final existing = await _db.timersDao.getActiveTimer();
      if (existing != null && !replaceExisting) {
        throw ActiveTimerConflictException(
          'A timer for "${existing.habitNameSnapshot}" is already active.',
        );
      }

      final String habitName;
      final String iconKey;
      final int colorValue;
      final double ratio;

      if (type == TransactionType.earn) {
        final good = await _db.habitsDao.getGoodHabitById(habitId);
        if (good == null) {
          throw HabitNotFoundException('Good habit "$habitId" not found.');
        }
        habitName = good.name;
        iconKey = good.iconKey;
        colorValue = good.colorValue;
        ratio = good.ratioNumerator / good.ratioDenominator;
      } else {
        final reward = await _db.habitsDao.getRewardHabitById(habitId);
        if (reward == null) {
          throw HabitNotFoundException('Reward habit "$habitId" not found.');
        }
        habitName = reward.name;
        iconKey = reward.iconKey;
        colorValue = reward.colorValue;
        ratio = reward.costMultiplier;
      }

      final now = _nowUtc().toUtc();
      final timer = ActiveTimer(
        type: type,
        habitId: habitId,
        habitNameSnapshot: habitName,
        iconKey: iconKey,
        colorValue: colorValue,
        ratio: ratio,
        startedAt: now,
        lastResumedAt: now,
        accumulatedSeconds: 0,
        isPaused: false,
      );

      await _db.timersDao.upsertActiveTimer(
        ActiveTimersCompanion(
          id: const Value(1),
          type: Value(type),
          goodHabitId: Value(type == TransactionType.earn ? habitId : null),
          rewardHabitId: Value(type == TransactionType.spend ? habitId : null),
          habitNameSnapshot: Value(habitName),
          iconKey: Value(iconKey),
          colorValue: Value(colorValue),
          ratio: Value(ratio),
          startedAt: Value(now),
          lastResumedAt: Value(now),
          accumulatedSeconds: const Value(0),
          isPaused: const Value(false),
        ),
      );
      return timer;
    });
  }

  @override
  Future<ActiveTimer> pauseTimer() {
    return _db.transaction(() async {
      final row = await _db.timersDao.getActiveTimer();
      if (row == null) {
        throw const NoActiveTimerException('No active timer to pause.');
      }
      final current = row.toDomain();
      if (current.isPaused) return current;

      final now = _nowUtc().toUtc();
      final totalElapsed = current.elapsedSecondsAt(now);

      await _db.timersDao.upsertActiveTimer(
        ActiveTimersCompanion(
          id: const Value(1),
          type: Value(row.type),
          goodHabitId: Value(row.goodHabitId),
          rewardHabitId: Value(row.rewardHabitId),
          habitNameSnapshot: Value(row.habitNameSnapshot),
          iconKey: Value(row.iconKey),
          colorValue: Value(row.colorValue),
          ratio: Value(row.ratio),
          startedAt: Value(row.startedAt),
          lastResumedAt: const Value(null),
          accumulatedSeconds: Value(totalElapsed),
          isPaused: const Value(true),
        ),
      );

      return ActiveTimer(
        type: current.type,
        habitId: current.habitId,
        habitNameSnapshot: current.habitNameSnapshot,
        iconKey: current.iconKey,
        colorValue: current.colorValue,
        ratio: current.ratio,
        startedAt: current.startedAt,
        lastResumedAt: null,
        accumulatedSeconds: totalElapsed,
        isPaused: true,
      );
    });
  }

  @override
  Future<ActiveTimer> resumeTimer() {
    return _db.transaction(() async {
      final row = await _db.timersDao.getActiveTimer();
      if (row == null) {
        throw const NoActiveTimerException('No active timer to resume.');
      }
      final current = row.toDomain();
      if (!current.isPaused) return current;

      final now = _nowUtc().toUtc();
      await _db.timersDao.upsertActiveTimer(
        ActiveTimersCompanion(
          id: const Value(1),
          type: Value(row.type),
          goodHabitId: Value(row.goodHabitId),
          rewardHabitId: Value(row.rewardHabitId),
          habitNameSnapshot: Value(row.habitNameSnapshot),
          iconKey: Value(row.iconKey),
          colorValue: Value(row.colorValue),
          ratio: Value(row.ratio),
          startedAt: Value(row.startedAt),
          lastResumedAt: Value(now),
          accumulatedSeconds: Value(row.accumulatedSeconds),
          isPaused: const Value(false),
        ),
      );

      return ActiveTimer(
        type: current.type,
        habitId: current.habitId,
        habitNameSnapshot: current.habitNameSnapshot,
        iconKey: current.iconKey,
        colorValue: current.colorValue,
        ratio: current.ratio,
        startedAt: current.startedAt,
        lastResumedAt: now,
        accumulatedSeconds: current.accumulatedSeconds,
        isPaused: false,
      );
    });
  }

  @override
  Future<void> cancelTimer() {
    return _db.timersDao.clearActiveTimer();
  }

  @override
  Future<LedgerTransaction> finishAndLogTimer({String? note}) {
    return _db.transaction(() async {
      final row = await _db.timersDao.getActiveTimer();
      if (row == null) {
        throw const NoActiveTimerException('No active timer to finish.');
      }
      final timer = row.toDomain();
      final now = _nowUtc().toUtc();
      final elapsedSeconds = timer.elapsedSecondsAt(now);

      if (elapsedSeconds <= 0) {
        throw const InvalidDurationException(
          'Timer must run for at least 1 second before logging.',
        );
      }

      final LedgerTransaction loggedTx;
      if (timer.type == TransactionType.earn) {
        loggedTx = await _ledgerRepository.logGoodHabit(
          goodHabitId: timer.habitId,
          loggedSeconds: elapsedSeconds,
          occurredAt: now,
          note: note,
        );
      } else {
        loggedTx = await _ledgerRepository.logRewardHabit(
          rewardHabitId: timer.habitId,
          loggedSeconds: elapsedSeconds,
          occurredAt: now,
          note: note,
        );
      }

      await _db.timersDao.clearActiveTimer();
      return loggedTx;
    });
  }
}
