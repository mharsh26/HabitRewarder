import 'package:drift/drift.dart';
import '../../domain/models/active_timer.dart';
import '../../domain/models/good_habit.dart';
import '../../domain/models/ledger_entry_view.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../domain/models/reward_habit.dart';
import '../database/app_database.dart';

extension GoodHabitRowMapper on GoodHabitRow {
  GoodHabit toDomain() {
    return GoodHabit(
      id: id,
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      ratioNumerator: ratioNumerator,
      ratioDenominator: ratioDenominator,
      sortOrder: sortOrder,
      isArchived: isArchived,
      createdAt: createdAt.toUtc(),
      updatedAt: updatedAt.toUtc(),
      archivedAt: archivedAt?.toUtc(),
    );
  }
}

extension GoodHabitCompanionMapper on GoodHabit {
  GoodHabitsCompanion toCompanion() {
    return GoodHabitsCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      ratioNumerator: Value(ratioNumerator),
      ratioDenominator: Value(ratioDenominator),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt.toUtc()),
      updatedAt: Value(updatedAt.toUtc()),
      archivedAt: Value(archivedAt?.toUtc()),
    );
  }
}

extension RewardHabitRowMapper on RewardHabitRow {
  RewardHabit toDomain() {
    return RewardHabit(
      id: id,
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      costMultiplier: costMultiplier,
      sortOrder: sortOrder,
      isArchived: isArchived,
      createdAt: createdAt.toUtc(),
      updatedAt: updatedAt.toUtc(),
      archivedAt: archivedAt?.toUtc(),
    );
  }
}

extension RewardHabitCompanionMapper on RewardHabit {
  RewardHabitsCompanion toCompanion() {
    return RewardHabitsCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      costMultiplier: Value(costMultiplier),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt.toUtc()),
      updatedAt: Value(updatedAt.toUtc()),
      archivedAt: Value(archivedAt?.toUtc()),
    );
  }
}

extension LedgerTransactionRowMapper on LedgerTransactionRow {
  LedgerTransaction toDomain() {
    final resolvedHabitId =
        type == TransactionType.earn ? goodHabitId! : rewardHabitId!;
    return LedgerTransaction(
      id: id,
      type: type,
      habitId: resolvedHabitId,
      habitNameSnapshot: habitNameSnapshot,
      loggedSeconds: loggedSeconds,
      balanceDeltaSeconds: balanceDeltaSeconds,
      appliedRatio: appliedRatio,
      note: note,
      occurredAt: occurredAt.toUtc(),
      createdAt: createdAt.toUtc(),
      isUndone: isUndone,
      undoneAt: undoneAt?.toUtc(),
    );
  }
}

extension LedgerTransactionCompanionMapper on LedgerTransaction {
  LedgerTransactionsCompanion toCompanion() {
    return LedgerTransactionsCompanion(
      id: Value(id),
      type: Value(type),
      goodHabitId: Value(type == TransactionType.earn ? habitId : null),
      rewardHabitId: Value(type == TransactionType.spend ? habitId : null),
      habitNameSnapshot: Value(habitNameSnapshot),
      loggedSeconds: Value(loggedSeconds),
      balanceDeltaSeconds: Value(balanceDeltaSeconds),
      appliedRatio: Value(appliedRatio),
      note: Value(note),
      occurredAt: Value(occurredAt.toUtc()),
      createdAt: Value(createdAt.toUtc()),
      isUndone: Value(isUndone),
      undoneAt: Value(undoneAt?.toUtc()),
    );
  }
}

extension ActiveTimerRowMapper on ActiveTimerRow {
  ActiveTimer toDomain() {
    final resolvedHabitId =
        type == TransactionType.earn ? goodHabitId! : rewardHabitId!;
    return ActiveTimer(
      type: type,
      habitId: resolvedHabitId,
      habitNameSnapshot: habitNameSnapshot,
      iconKey: iconKey,
      colorValue: colorValue,
      ratio: ratio,
      startedAt: startedAt.toUtc(),
      lastResumedAt: lastResumedAt?.toUtc(),
      accumulatedSeconds: accumulatedSeconds,
      isPaused: isPaused,
    );
  }
}

LedgerEntryView mapJoinedLedgerRow({
  required LedgerTransactionRow txRow,
  GoodHabitRow? goodRow,
  RewardHabitRow? rewardRow,
}) {
  final tx = txRow.toDomain();
  if (tx.type == TransactionType.earn) {
    return LedgerEntryView(
      transaction: tx,
      iconKey: goodRow?.iconKey,
      colorValue: goodRow?.colorValue,
      habitIsArchived: goodRow?.isArchived ?? false,
    );
  }
  return LedgerEntryView(
    transaction: tx,
    iconKey: rewardRow?.iconKey,
    colorValue: rewardRow?.colorValue,
    habitIsArchived: rewardRow?.isArchived ?? false,
  );
}
