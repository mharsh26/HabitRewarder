import 'package:drift/drift.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../converters/utc_millis_converter.dart';
import 'good_habits_table.dart';
import 'reward_habits_table.dart';

@DataClassName('ActiveTimerRow')
class ActiveTimers extends Table {
  @override
  String get tableName => 'active_timers';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get type => textEnum<TransactionType>()();

  TextColumn get goodHabitId => text()
      .nullable()
      .references(GoodHabits, #id, onDelete: KeyAction.cascade)();

  TextColumn get rewardHabitId => text()
      .nullable()
      .references(RewardHabits, #id, onDelete: KeyAction.cascade)();

  TextColumn get habitNameSnapshot => text()();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();
  RealColumn get ratio => real()();

  IntColumn get startedAt => integer().map(const UtcMillisConverter())();
  IntColumn get lastResumedAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  IntColumn get accumulatedSeconds =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isPaused => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'CHECK (id = 1)',
        "CHECK ((type = 'earn' AND good_habit_id IS NOT NULL AND reward_habit_id IS NULL) OR (type = 'spend' AND reward_habit_id IS NOT NULL AND good_habit_id IS NULL))",
        'CHECK (accumulated_seconds >= 0)',
        'CHECK (ratio > 0)',
      ];
}
