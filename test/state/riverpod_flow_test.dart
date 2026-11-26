import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_rewarder/data/database/app_database.dart';
import 'package:habit_rewarder/state/balance_providers.dart';
import 'package:habit_rewarder/state/database_providers.dart';
import 'package:habit_rewarder/state/habit_providers.dart';
import 'package:habit_rewarder/state/ledger_providers.dart';

void main() {
  test('Riverpod controllers reactively update balance and ledger', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final emittedBalances = <int>[];
    final sub = container.listen<AsyncValue<int>>(
      rewardBalanceSecondsProvider,
      (_, next) {
        if (next.hasValue) {
          emittedBalances.add(next.requireValue);
        }
      },
      fireImmediately: true,
    );
    addTearDown(sub.close);

    // Wait for initial 0 balance emission
    await container.read(rewardBalanceSecondsProvider.future);

    final habit = await container
        .read(habitActionsControllerProvider.notifier)
        .saveGoodHabit(
          name: 'Study',
          iconKey: 'study',
          colorValue: 0xFF3949AB,
          ratioNumerator: 20,
          ratioDenominator: 60,
        );
    expect(habit, isNotNull);

    final reward = await container
        .read(habitActionsControllerProvider.notifier)
        .saveRewardHabit(
          name: 'Gaming',
          iconKey: 'gamepad',
          colorValue: 0xFFD81B60,
          costMultiplier: 1.0,
        );
    expect(reward, isNotNull);

    await container.read(loggingControllerProvider.notifier).logGoodHabit(
          goodHabitId: habit!.id,
          loggedSeconds: 1800, // 30 mins -> +10 mins (600s)
        );
    await pumpEventQueue();
    expect(emittedBalances.last, 600);

    await container.read(loggingControllerProvider.notifier).logRewardHabit(
          rewardHabitId: reward!.id,
          loggedSeconds: 1200, // 20 mins -> -1200s => -600s balance
        );
    await pumpEventQueue();
    expect(emittedBalances.last, -600);
    expect(emittedBalances, containsAllInOrder([0, 600, -600]));
  });
}
