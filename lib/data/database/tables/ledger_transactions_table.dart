import 'package:drift/drift.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../converters/utc_millis_converter.dart';
import 'good_habits_table.dart';
import 'reward_habits_table.dart';

@DataClassName('LedgerTransactionRow')
@TableIndex(name: 'idx_ledger_occurred_at', columns: {#occurredAt})
@TableIndex(
  name: 'idx_ledger_active_balance',
  columns: {#isUndone, #balanceDeltaSeconds},
)
@TableIndex(name: 'idx_ledger_good_habit', columns: {#goodHabitId})
@TableIndex(name: 'idx_ledger_reward_habit', columns: {#rewardHabitId})
class LedgerTransactions extends Table {
  @override
  String get tableName => 'ledger_transactions';

  TextColumn get id => text()();
  TextColumn get type => textEnum<TransactionType>()();

  TextColumn get goodHabitId => text()
      .nullable()
      .references(GoodHabits, #id, onDelete: KeyAction.restrict)();

  TextColumn get rewardHabitId => text()
      .nullable()
      .references(RewardHabits, #id, onDelete: KeyAction.restrict)();

  TextColumn get habitNameSnapshot => text()();
  IntColumn get loggedSeconds => integer()();
  IntColumn get balanceDeltaSeconds => integer()();
  RealColumn get appliedRatio => real()();
  TextColumn get note => text().nullable()();

  IntColumn get occurredAt => integer().map(const UtcMillisConverter())();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  BoolColumn get isUndone => boolean().withDefault(const Constant(false))();
  IntColumn get undoneAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'CHECK (logged_seconds > 0)',
        'CHECK (applied_ratio > 0)',
        "CHECK ((type = 'earn' AND good_habit_id IS NOT NULL AND reward_habit_id IS NULL AND balance_delta_seconds >= 0) OR (type = 'spend' AND reward_habit_id IS NOT NULL AND good_habit_id IS NULL AND balance_delta_seconds <= 0))",
        'CHECK ((is_undone = 0 AND undone_at IS NULL) OR (is_undone = 1 AND undone_at IS NOT NULL))',
      ];
}
