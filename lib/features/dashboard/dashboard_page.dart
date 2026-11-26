import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/widgets/log_habit_sheet.dart';
import '../../../domain/models/daily_summary.dart';
import '../../../state/balance_providers.dart';
import '../../../state/habit_providers.dart';
import '../../../state/timer_providers.dart';
import 'widgets/active_timer_banner.dart';
import 'widgets/quick_habit_section.dart';
import 'widgets/reward_balance_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(rewardBalanceSecondsProvider);
    final summaryAsync = ref.watch(todaySummaryProvider);
    final activeTimer = ref.watch(activeTimerProvider).valueOrNull;
    final goodHabits =
        ref.watch(goodHabitsProvider(false)).valueOrNull ?? const [];
    final rewardHabits =
        ref.watch(rewardHabitsProvider(false)).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('HabitRewarder')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RewardBalanceCard(
            balanceSeconds: balanceAsync.valueOrNull ?? 0,
            todaySummary: summaryAsync.valueOrNull ?? DailySummary.empty,
          ),
          if (activeTimer != null) ...[
            const SizedBox(height: 14),
            ActiveTimerBanner(timer: activeTimer),
          ],
          const SizedBox(height: 20),
          QuickHabitSection(
            title: 'Earn — Good Habits',
            emptyLabel: 'No Good Habits yet. Create one to start earning.',
            onManageTap: () => context.go(AppRoutes.habits),
            items: goodHabits
                .map(
                  (habit) => QuickHabitTileItem(
                    id: habit.id,
                    name: habit.name,
                    iconKey: habit.iconKey,
                    colorValue: habit.colorValue,
                    rateLabel:
                        '${habit.ratioDenominator}m -> ${habit.ratioNumerator}m reward',
                    onTap: () => showLogHabitSheet(
                      context,
                      target: LogHabitTarget.good(habit),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          QuickHabitSection(
            title: 'Spend — Reward Habits',
            emptyLabel: 'No Reward Habits yet. Add rewards like Gaming or TV.',
            onManageTap: () => context.go(AppRoutes.habits),
            items: rewardHabits
                .map(
                  (habit) => QuickHabitTileItem(
                    id: habit.id,
                    name: habit.name,
                    iconKey: habit.iconKey,
                    colorValue: habit.colorValue,
                    rateLabel:
                        'Cost: ${habit.costMultiplier.toStringAsFixed(2)}x / min',
                    onTap: () => showLogHabitSheet(
                      context,
                      target: LogHabitTarget.reward(habit),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
