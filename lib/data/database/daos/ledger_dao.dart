import 'package:drift/drift.dart';
import '../../../domain/models/daily_summary.dart';
import '../../../domain/models/ledger_entry_view.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../../mappers/drift_mappers.dart';
import '../app_database.dart';
import '../tables/good_habits_table.dart';
import '../tables/ledger_transactions_table.dart';
import '../tables/reward_habits_table.dart';

part 'ledger_dao.g.dart';

@DriftAccessor(tables: [LedgerTransactions, GoodHabits, RewardHabits])
class LedgerDao extends DatabaseAccessor<AppDatabase> with _$LedgerDaoMixin {
  LedgerDao(super.db);

  Stream<int> watchBalanceSeconds() {
    final sumExpr = ledgerTransactions.balanceDeltaSeconds.sum();
    final query = selectOnly(ledgerTransactions)
      ..addColumns([sumExpr])
      ..where(ledgerTransactions.isUndone.equals(false));
    return query.watchSingle().map((row) => row.read(sumExpr) ?? 0);
  }

  Future<int> getBalanceSeconds() async {
    final sumExpr = ledgerTransactions.balanceDeltaSeconds.sum();
    final query = selectOnly(ledgerTransactions)
      ..addColumns([sumExpr])
      ..where(ledgerTransactions.isUndone.equals(false));
    final row = await query.getSingle();
    return row.read(sumExpr) ?? 0;
  }

  Stream<DailySummary> watchDailySummary(DateTime localDay) {
    final localStart = DateTime(localDay.year, localDay.month, localDay.day);
    final startUtcMs = localStart.toUtc().millisecondsSinceEpoch;
    final endUtcMs =
        localStart.add(const Duration(days: 1)).toUtc().millisecondsSinceEpoch;

    final query = select(ledgerTransactions)
      ..where(
        (t) =>
            t.isUndone.equals(false) &
            t.occurredAt.isBiggerOrEqualValue(startUtcMs) &
            t.occurredAt.isSmallerThanValue(endUtcMs),
      );

    return query.watch().map((rows) {
      var earned = 0;
      var spent = 0;
      for (final row in rows) {
        if (row.type == TransactionType.earn) {
          earned += row.balanceDeltaSeconds;
        } else {
          spent += row.balanceDeltaSeconds.abs();
        }
      }
      return DailySummary(earnedSeconds: earned, spentSeconds: spent);
    });
  }

  Stream<List<LedgerEntryView>> watchTransactions({
    TransactionType? typeFilter,
    String? habitIdFilter,
    bool includeUndone = true,
    int? limit,
  }) {
    final query = _buildJoinedQuery();
    final predicates = <Expression<bool>>[];
    if (typeFilter != null) {
      predicates.add(ledgerTransactions.type.equalsValue(typeFilter));
    }
    if (habitIdFilter != null) {
      predicates.add(
        ledgerTransactions.goodHabitId.equals(habitIdFilter) |
            ledgerTransactions.rewardHabitId.equals(habitIdFilter),
      );
    }
    if (!includeUndone) {
      predicates.add(ledgerTransactions.isUndone.equals(false));
    }
    if (predicates.isNotEmpty) {
      query.where(predicates.reduce((a, b) => a & b));
    }
    query.orderBy([
      OrderingTerm.desc(ledgerTransactions.occurredAt),
      OrderingTerm.desc(ledgerTransactions.createdAt),
    ]);
    if (limit != null && limit > 0) {
      query.limit(limit);
    }

    return query.watch().map((rows) => rows.map(_readJoinedRow).toList());
  }

  Future<LedgerEntryView?> getTransactionViewById(String id) async {
    final query = _buildJoinedQuery()
      ..where(ledgerTransactions.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _readJoinedRow(row);
  }

  Future<LedgerTransactionRow?> getRawTransactionById(String id) {
    return (select(ledgerTransactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertTransaction(LedgerTransactionsCompanion entry) {
    return into(ledgerTransactions).insert(entry);
  }

  Future<void> markTransactionUndone({
    required String transactionId,
    required DateTime undoneAtUtc,
  }) {
    return (update(ledgerTransactions)
          ..where((t) => t.id.equals(transactionId)))
        .write(
      LedgerTransactionsCompanion(
        isUndone: const Value(true),
        undoneAt: Value(undoneAtUtc.toUtc()),
      ),
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _buildJoinedQuery() {
    return select(ledgerTransactions).join([
      leftOuterJoin(
        goodHabits,
        goodHabits.id.equalsExp(ledgerTransactions.goodHabitId),
      ),
      leftOuterJoin(
        rewardHabits,
        rewardHabits.id.equalsExp(ledgerTransactions.rewardHabitId),
      ),
    ]);
  }

  LedgerEntryView _readJoinedRow(TypedResult row) {
    return mapJoinedLedgerRow(
      txRow: row.readTable(ledgerTransactions),
      goodRow: row.readTableOrNull(goodHabits),
      rewardRow: row.readTableOrNull(rewardHabits),
    );
  }
}
