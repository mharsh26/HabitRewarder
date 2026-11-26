import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/utils/json_converters.dart';

part 'ledger_transaction.g.dart';

@JsonEnum()
enum TransactionType {
  @JsonValue('earn')
  earn,
  @JsonValue('spend')
  spend,
}

/// Immutable audit record of an earn or spend event in the Reward Balance ledger.
@JsonSerializable()
class LedgerTransaction extends Equatable {
  final String id;
  final TransactionType type;
  final String habitId;
  final String habitNameSnapshot;

  /// Raw duration logged by the user in seconds (always > 0).
  final int loggedSeconds;

  /// Signed impact on Reward Balance in seconds (+ for earn, - for spend).
  final int balanceDeltaSeconds;

  /// Snapshot of conversionRatio or costMultiplier at logging time.
  final double appliedRatio;

  final String? note;

  @UtcDateTimeConverter()
  final DateTime occurredAt;

  @UtcDateTimeConverter()
  final DateTime createdAt;

  final bool isUndone;

  @NullableUtcDateTimeConverter()
  final DateTime? undoneAt;

  const LedgerTransaction({
    required this.id,
    required this.type,
    required this.habitId,
    required this.habitNameSnapshot,
    required this.loggedSeconds,
    required this.balanceDeltaSeconds,
    required this.appliedRatio,
    this.note,
    required this.occurredAt,
    required this.createdAt,
    this.isUndone = false,
    this.undoneAt,
  });

  factory LedgerTransaction.fromJson(Map<String, dynamic> json) =>
      _$LedgerTransactionFromJson(json);

  Map<String, dynamic> toJson() => _$LedgerTransactionToJson(this);

  LedgerTransaction copyWith({
    String? id,
    TransactionType? type,
    String? habitId,
    String? habitNameSnapshot,
    int? loggedSeconds,
    int? balanceDeltaSeconds,
    double? appliedRatio,
    String? note,
    bool clearNote = false,
    DateTime? occurredAt,
    DateTime? createdAt,
    bool? isUndone,
    DateTime? undoneAt,
    bool clearUndoneAt = false,
  }) {
    return LedgerTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      habitId: habitId ?? this.habitId,
      habitNameSnapshot: habitNameSnapshot ?? this.habitNameSnapshot,
      loggedSeconds: loggedSeconds ?? this.loggedSeconds,
      balanceDeltaSeconds: balanceDeltaSeconds ?? this.balanceDeltaSeconds,
      appliedRatio: appliedRatio ?? this.appliedRatio,
      note: clearNote ? null : (note ?? this.note),
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      isUndone: isUndone ?? this.isUndone,
      undoneAt: clearUndoneAt ? null : (undoneAt ?? this.undoneAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        habitId,
        habitNameSnapshot,
        loggedSeconds,
        balanceDeltaSeconds,
        appliedRatio,
        note,
        occurredAt,
        createdAt,
        isUndone,
        undoneAt,
      ];
}
