import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/active_timer.dart';
import '../domain/models/ledger_transaction.dart';
import 'database_providers.dart';

final activeTimerProvider = StreamProvider<ActiveTimer?>((ref) {
  return ref.watch(timerRepositoryProvider).watchActiveTimer();
});

/// Emits live elapsed seconds for the current [activeTimerProvider], ticking once
/// per second only while a timer is actively running (not paused).
final liveTimerElapsedSecondsProvider = StreamProvider.autoDispose<int>((ref) {
  final timerAsync = ref.watch(activeTimerProvider);
  final timer = timerAsync.valueOrNull;
  if (timer == null) {
    return Stream.value(0);
  }
  if (timer.isPaused) {
    return Stream.value(timer.elapsedSecondsAt(DateTime.now().toUtc()));
  }

  Stream<int> tickStream() async* {
    yield timer.elapsedSecondsAt(DateTime.now().toUtc());
    await for (final _ in Stream<void>.periodic(const Duration(seconds: 1))) {
      yield timer.elapsedSecondsAt(DateTime.now().toUtc());
    }
  }

  return tickStream();
});

final activeTimerControllerProvider =
    AsyncNotifierProvider<ActiveTimerController, void>(
  ActiveTimerController.new,
);

class ActiveTimerController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<ActiveTimer?> startTimer({
    required TransactionType type,
    required String habitId,
    bool replaceExisting = false,
  }) async {
    state = const AsyncLoading();
    ActiveTimer? timer;
    state = await AsyncValue.guard(() async {
      timer = await ref.read(timerRepositoryProvider).startTimer(
            type: type,
            habitId: habitId,
            replaceExisting: replaceExisting,
          );
    });
    return timer;
  }

  Future<void> pauseTimer() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(timerRepositoryProvider).pauseTimer(),
    );
  }

  Future<void> resumeTimer() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(timerRepositoryProvider).resumeTimer(),
    );
  }

  Future<void> cancelTimer() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(timerRepositoryProvider).cancelTimer(),
    );
  }

  Future<LedgerTransaction?> finishAndLog({String? note}) async {
    state = const AsyncLoading();
    LedgerTransaction? tx;
    state = await AsyncValue.guard(() async {
      tx = await ref.read(timerRepositoryProvider).finishAndLogTimer(
            note: note,
          );
    });
    return tx;
  }
}
