import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/utils/json_converters.dart';
import 'good_habit.dart';
import 'ledger_transaction.dart';
import 'reward_habit.dart';

part 'backup_payload.g.dart';

/// Versioned, cross-platform backup envelope portable between Android and iOS.
@JsonSerializable()
class BackupPayload extends Equatable {
  static const int currentSchemaVersion = 1;

  final int schemaVersion;

  @UtcDateTimeConverter()
  final DateTime exportedAt;

  final List<GoodHabit> goodHabits;
  final List<RewardHabit> rewardHabits;
  final List<LedgerTransaction> transactions;

  const BackupPayload({
    required this.schemaVersion,
    required this.exportedAt,
    required this.goodHabits,
    required this.rewardHabits,
    required this.transactions,
  });

  factory BackupPayload.fromJson(Map<String, dynamic> json) =>
      _$BackupPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$BackupPayloadToJson(this);

  @override
  List<Object?> get props => [
        schemaVersion,
        exportedAt,
        goodHabits,
        rewardHabits,
        transactions,
      ];
}

/// Dry-run inspection summary generated before committing a restore.
class BackupPreview extends Equatable {
  final BackupPayload payload;
  final int activeTransactionCount;
  final int undoneTransactionCount;
  final int resultingBalanceSeconds;

  const BackupPreview({
    required this.payload,
    required this.activeTransactionCount,
    required this.undoneTransactionCount,
    required this.resultingBalanceSeconds,
  });

  int get schemaVersion => payload.schemaVersion;
  DateTime get exportedAt => payload.exportedAt;
  int get goodHabitCount => payload.goodHabits.length;
  int get rewardHabitCount => payload.rewardHabits.length;
  int get totalTransactionCount => payload.transactions.length;

  @override
  List<Object?> get props => [
        payload,
        activeTransactionCount,
        undoneTransactionCount,
        resultingBalanceSeconds,
      ];
}

/// Result summary emitted after a Replace All restore completes.
class RestoreResult extends Equatable {
  final int goodHabitsRestored;
  final int rewardHabitsRestored;
  final int transactionsRestored;
  final int resultingBalanceSeconds;

  const RestoreResult({
    required this.goodHabitsRestored,
    required this.rewardHabitsRestored,
    required this.transactionsRestored,
    required this.resultingBalanceSeconds,
  });

  @override
  List<Object?> get props => [
        goodHabitsRestored,
        rewardHabitsRestored,
        transactionsRestored,
        resultingBalanceSeconds,
      ];
}
