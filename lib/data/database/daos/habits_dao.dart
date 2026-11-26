import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/good_habits_table.dart';
import '../tables/reward_habits_table.dart';

part 'habits_dao.g.dart';

@DriftAccessor(tables: [GoodHabits, RewardHabits])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  HabitsDao(super.db);

  Stream<List<GoodHabitRow>> watchGoodHabits({bool includeArchived = false}) {
    final query = select(goodHabits);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.isArchived),
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.createdAt),
    ]);
    return query.watch();
  }

  Stream<List<RewardHabitRow>> watchRewardHabits({
    bool includeArchived = false,
  }) {
    final query = select(rewardHabits);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.isArchived),
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.createdAt),
    ]);
    return query.watch();
  }

  Future<GoodHabitRow?> getGoodHabitById(String id) {
    return (select(goodHabits)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<RewardHabitRow?> getRewardHabitById(String id) {
    return (select(rewardHabits)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> getNextGoodHabitSortOrder() async {
    final maxExpr = goodHabits.sortOrder.max();
    final query = selectOnly(goodHabits)..addColumns([maxExpr]);
    final row = await query.getSingle();
    return (row.read(maxExpr) ?? -1) + 1;
  }

  Future<int> getNextRewardHabitSortOrder() async {
    final maxExpr = rewardHabits.sortOrder.max();
    final query = selectOnly(rewardHabits)..addColumns([maxExpr]);
    final row = await query.getSingle();
    return (row.read(maxExpr) ?? -1) + 1;
  }

  Future<void> insertGoodHabit(GoodHabitsCompanion entry) {
    return into(goodHabits).insert(entry);
  }

  Future<void> updateGoodHabit(String id, GoodHabitsCompanion entry) {
    return (update(goodHabits)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<void> insertRewardHabit(RewardHabitsCompanion entry) {
    return into(rewardHabits).insert(entry);
  }

  Future<void> updateRewardHabit(String id, RewardHabitsCompanion entry) {
    return (update(rewardHabits)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<void> reorderGoodHabits(
    List<String> orderedIds,
    DateTime updatedAtUtc,
  ) {
    return transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(goodHabits)..where((t) => t.id.equals(orderedIds[i])))
            .write(
          GoodHabitsCompanion(
            sortOrder: Value(i),
            updatedAt: Value(updatedAtUtc),
          ),
        );
      }
    });
  }

  Future<void> reorderRewardHabits(
    List<String> orderedIds,
    DateTime updatedAtUtc,
  ) {
    return transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(rewardHabits)..where((t) => t.id.equals(orderedIds[i])))
            .write(
          RewardHabitsCompanion(
            sortOrder: Value(i),
            updatedAt: Value(updatedAtUtc),
          ),
        );
      }
    });
  }
}
