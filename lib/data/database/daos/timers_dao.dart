import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/active_timers_table.dart';

part 'timers_dao.g.dart';

@DriftAccessor(tables: [ActiveTimers])
class TimersDao extends DatabaseAccessor<AppDatabase> with _$TimersDaoMixin {
  TimersDao(super.db);

  Stream<ActiveTimerRow?> watchActiveTimer() {
    return (select(activeTimers)..where((t) => t.id.equals(1)))
        .watchSingleOrNull();
  }

  Future<ActiveTimerRow?> getActiveTimer() {
    return (select(activeTimers)..where((t) => t.id.equals(1)))
        .getSingleOrNull();
  }

  Future<void> upsertActiveTimer(ActiveTimersCompanion entry) {
    return into(activeTimers).insertOnConflictUpdate(entry);
  }

  Future<void> clearActiveTimer() {
    return (delete(activeTimers)..where((t) => t.id.equals(1))).go();
  }
}
