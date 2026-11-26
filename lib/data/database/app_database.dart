import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../domain/models/ledger_transaction.dart';
import 'converters/utc_millis_converter.dart';
import 'daos/backup_dao.dart';
import 'daos/habits_dao.dart';
import 'daos/ledger_dao.dart';
import 'daos/timers_dao.dart';
import 'tables/active_timers_table.dart';
import 'tables/good_habits_table.dart';
import 'tables/ledger_transactions_table.dart';
import 'tables/reward_habits_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    GoodHabits,
    RewardHabits,
    LedgerTransactions,
    ActiveTimers,
  ],
  daos: [
    HabitsDao,
    LedgerDao,
    TimersDao,
    BackupDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'habit_rewarder'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
