import 'package:drift/drift.dart';
import '../converters/utc_millis_converter.dart';

@DataClassName('GoodHabitRow')
@TableIndex(
  name: 'idx_good_habits_active_sort',
  columns: {#isArchived, #sortOrder},
)
class GoodHabits extends Table {
  @override
  String get tableName => 'good_habits';

  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();

  IntColumn get ratioNumerator => integer()();
  IntColumn get ratioDenominator => integer()();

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
        'CHECK (ratio_numerator > 0)',
        'CHECK (ratio_denominator > 0)',
      ];
}
