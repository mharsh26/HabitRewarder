import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/active_timers_table.dart';
import '../tables/good_habits_table.dart';
import '../tables/ledger_transactions_table.dart';
import '../tables/reward_habits_table.dart';

part 'backup_dao.g.dart';

class DatabaseSnapshot {
  final List<GoodHabitRow> goodHabits;
  final List<RewardHabitRow> rewardHabits;
  final List<LedgerTransactionRow> transactions;

  const DatabaseSnapshot({
    required this.goodHabits,
    required this.rewardHabits,
    required this.transactions,
  });
}

@DriftAccessor(
  tables: [GoodHabits, RewardHabits, LedgerTransactions, ActiveTimers],
)
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.db);

  Future<DatabaseSnapshot> readFullSnapshot() {
    return transaction(() async {
      final good = await (select(goodHabits)
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();
      final reward = await (select(rewardHabits)
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();
      final txs = await (select(ledgerTransactions)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
      return DatabaseSnapshot(
        goodHabits: good,
        rewardHabits: reward,
        transactions: txs,
      );
    });
  }

  Future<void> replaceAllData({
    required List<GoodHabitsCompanion> goodHabitCompanions,
    required List<RewardHabitsCompanion> rewardHabitCompanions,
    required List<LedgerTransactionsCompanion> transactionCompanions,
  }) {
    return transaction(() async {
      // Clear child/timer rows first to satisfy SQLite foreign key constraints.
      await delete(activeTimers).go();
      await delete(ledgerTransactions).go();
      await delete(goodHabits).go();
      await delete(rewardHabits).go();

      await batch((b) {
        if (goodHabitCompanions.isNotEmpty) {
          b.insertAll(goodHabits, goodHabitCompanions);
        }
        if (rewardHabitCompanions.isNotEmpty) {
          b.insertAll(rewardHabits, rewardHabitCompanions);
        }
        if (transactionCompanions.isNotEmpty) {
          b.insertAll(ledgerTransactions, transactionCompanions);
        }
      });
    });
  }
}
