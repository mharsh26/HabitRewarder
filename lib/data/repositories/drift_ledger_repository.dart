import '../../core/errors/domain_exceptions.dart';
import '../../core/utils/uuid_generator.dart';
import '../../domain/models/daily_summary.dart';
import '../../domain/models/ledger_entry_view.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../domain/repositories/ledger_repository.dart';
import '../../domain/services/reward_balance_engine.dart';
import '../database/app_database.dart';
import '../mappers/drift_mappers.dart';

class DriftLedgerRepository implements LedgerRepository {
  final AppDatabase _db;
  final RewardBalanceEngine _engine;
  final IdGenerator _generateId;
  final DateTime Function() _nowUtc;

  DriftLedgerRepository(
    this._db,
    this._engine, {
    IdGenerator generateId = generateUuid,
    DateTime Function()? nowUtc,
  })  : _generateId = generateId,
        _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  @override
  Stream<int> watchRewardBalanceSeconds() {
    return _db.ledgerDao.watchBalanceSeconds();
  }

  @override
  Stream<DailySummary> watchDailySummary(DateTime localDay) {
    return _db.ledgerDao.watchDailySummary(localDay);
  }

  @override
  Stream<List<LedgerEntryView>> watchTransactions({
    TransactionType? typeFilter,
    String? habitIdFilter,
    bool includeUndone = true,
    int? limit,
  }) {
    return _db.ledgerDao.watchTransactions(
      typeFilter: typeFilter,
      habitIdFilter: habitIdFilter,
      includeUndone: includeUndone,
      limit: limit,
    );
  }

  @override
  Future<LedgerEntryView?> getTransactionById(String id) {
    return _db.ledgerDao.getTransactionViewById(id);
  }

  @override
  Future<LedgerTransaction> logGoodHabit({
    required String goodHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  }) {
    return _db.transaction(() async {
      final habit = await _db.habitsDao.getGoodHabitById(goodHabitId);
      if (habit == null) {
        throw HabitNotFoundException('Good habit "$goodHabitId" not found.');
      }

      final earnedSeconds = _engine.calculateEarnedSeconds(
        loggedSeconds: loggedSeconds,
        ratioNumerator: habit.ratioNumerator,
        ratioDenominator: habit.ratioDenominator,
      );

      final now = _nowUtc().toUtc();
      final tx = LedgerTransaction(
        id: _generateId(),
        type: TransactionType.earn,
        habitId: habit.id,
        habitNameSnapshot: habit.name,
        loggedSeconds: loggedSeconds,
        balanceDeltaSeconds: earnedSeconds,
        appliedRatio: habit.ratioNumerator / habit.ratioDenominator,
        note: _normalizeNote(note),
        occurredAt: (occurredAt ?? now).toUtc(),
        createdAt: now,
      );
      await _db.ledgerDao.insertTransaction(tx.toCompanion());
      return tx;
    });
  }

  @override
  Future<LedgerTransaction> logRewardHabit({
    required String rewardHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  }) {
    return _db.transaction(() async {
      final habit = await _db.habitsDao.getRewardHabitById(rewardHabitId);
      if (habit == null) {
        throw HabitNotFoundException(
          'Reward habit "$rewardHabitId" not found.',
        );
      }

      final spentSeconds = _engine.calculateSpentSeconds(
        loggedSeconds: loggedSeconds,
        costMultiplier: habit.costMultiplier,
      );

      final now = _nowUtc().toUtc();
      final tx = LedgerTransaction(
        id: _generateId(),
        type: TransactionType.spend,
        habitId: habit.id,
        habitNameSnapshot: habit.name,
        loggedSeconds: loggedSeconds,
        balanceDeltaSeconds: -spentSeconds,
        appliedRatio: habit.costMultiplier,
        note: _normalizeNote(note),
        occurredAt: (occurredAt ?? now).toUtc(),
        createdAt: now,
      );
      await _db.ledgerDao.insertTransaction(tx.toCompanion());
      return tx;
    });
  }

  @override
  Future<LedgerTransaction> undoTransaction(String transactionId) {
    return _db.transaction(() async {
      final row = await _db.ledgerDao.getRawTransactionById(transactionId);
      if (row == null) {
        throw TransactionNotFoundException(
          'Transaction "$transactionId" not found.',
        );
      }
      if (row.isUndone) {
        throw TransactionAlreadyUndoneException(
          'Transaction "$transactionId" has already been undone.',
        );
      }

      final now = _nowUtc().toUtc();
      await _db.ledgerDao.markTransactionUndone(
        transactionId: transactionId,
        undoneAtUtc: now,
      );

      return row.toDomain().copyWith(
            isUndone: true,
            undoneAt: now,
          );
    });
  }

  String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
