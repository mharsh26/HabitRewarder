import '../models/active_timer.dart';
import '../models/ledger_transaction.dart';

abstract interface class TimerRepository {
  /// Streams the currently persisted timer (running or paused), or `null` if idle.
  Stream<ActiveTimer?> watchActiveTimer();

  Future<ActiveTimer?> getActiveTimer();

  /// Starts a live timer for a Good Habit or Reward Habit.
  /// Throws [ActiveTimerConflictException] if another timer is already active
  /// unless [replaceExisting] is true.
  Future<ActiveTimer> startTimer({
    required TransactionType type,
    required String habitId,
    bool replaceExisting = false,
  });

  Future<ActiveTimer> pauseTimer();
  Future<ActiveTimer> resumeTimer();
  Future<void> cancelTimer();

  /// Stops the active timer and atomically logs its elapsed duration in seconds.
  Future<LedgerTransaction> finishAndLogTimer({String? note});
}
