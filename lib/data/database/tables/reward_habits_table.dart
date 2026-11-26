import 'package:drift/drift.dart';
import '../converters/utc_millis_converter.dart';

@DataClassName('RewardHabitRow')
@TableIndex(
  name: 'idx_reward_habits_active_sort',
  columns: {#isArchived, #sortOrder},
)
class RewardHabits extends Table {
  @override
  String get tableName => 'reward_habits';

  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();

  RealColumn get costMultiplier => real().withDefault(const Constant(1.0))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get archivedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'CHECK (cost_multiplier > 0)',
      ];
}
