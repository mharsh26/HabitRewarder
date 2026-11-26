import '../models/daily_summary.dart';
import '../models/ledger_entry_view.dart';
import '../models/ledger_transaction.dart';

abstract interface class LedgerRepository {
  /// Streams the unified Reward Balance in seconds (may be negative).
  Stream<int> watchRewardBalanceSeconds();

  /// Streams earned and spent totals in reward seconds for [localDay].
  Stream<DailySummary> watchDailySummary(DateTime localDay);

  /// Streams filtered ledger transactions enriched with habit icon/color metadata.
  Stream<List<LedgerEntryView>> watchTransactions({
    TransactionType? typeFilter,
    String? habitIdFilter,
    bool includeUndone = true,
    int? limit,
  });

  Future<LedgerEntryView?> getTransactionById(String id);

  /// Atomically logs a Good Habit session and adds `(loggedSeconds * ratio).round()`.
  Future<LedgerTransaction> logGoodHabit({
    required String goodHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  });

  /// Atomically logs a Reward Habit session and deducts `(loggedSeconds * costMultiplier).round()`.
  /// Allows negative balances (overdraft).
  Future<LedgerTransaction> logRewardHabit({
    required String rewardHabitId,
    required int loggedSeconds,
    DateTime? occurredAt,
    String? note,
  });

  /// Marks an active transaction as undone while preserving audit history.
  Future<LedgerTransaction> undoTransaction(String transactionId);
}
