import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_icons.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/log_habit_sheet.dart';
import '../../../domain/models/good_habit.dart';
import '../../../domain/models/reward_habit.dart';
import '../../../state/habit_providers.dart';

enum _HabitCategory { good, reward }

class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});

  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage> {
  _HabitCategory _category = _HabitCategory.good;
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final isGood = _category == _HabitCategory.good;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
        actions: [
          FilterChip(
            label: const Text('Archived'),
            selected: _showArchived,
            onSelected: (val) => setState(() => _showArchived = val),
          ),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          isGood ? AppRoutes.newGoodHabit : AppRoutes.newRewardHabit,
        ),
        icon: const Icon(Icons.add),
        label: Text(isGood ? 'Good Habit' : 'Reward Habit'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_HabitCategory>(
                segments: const [
                  ButtonSegment(
                    value: _HabitCategory.good,
                    icon: Icon(Icons.trending_up_rounded),
                    label: Text('Good Habits'),
                  ),
                  ButtonSegment(
                    value: _HabitCategory.reward,
                    icon: Icon(Icons.celebration_rounded),
                    label: Text('Reward Habits'),
                  ),
                ],
                selected: {_category},
                onSelectionChanged: (selection) {
                  setState(() => _category = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: isGood ? _buildGoodList() : _buildRewardList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodList() {
    final habitsAsync = ref.watch(goodHabitsProvider(_showArchived));
    return habitsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (habits) {
        if (habits.isEmpty) {
          return EmptyStateView(
            icon: Icons.trending_up_rounded,
            title: 'No Good Habits',
            subtitle:
                'Add habits like Reading, Workout, or Coding with custom reward ratios.',
            action: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.newGoodHabit),
              icon: const Icon(Icons.add),
              label: const Text('Create Good Habit'),
            ),
          );
        }

        if (_showArchived) {
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: habits.length,
            itemBuilder: (context, index) => _goodTile(habits[index], index),
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: habits.length,
          onReorder: (oldIndex, newIndex) =>
              _reorderGood(habits, oldIndex, newIndex),
          itemBuilder: (context, index) => _goodTile(habits[index], index),
        );
      },
    );
  }

  Widget _buildRewardList() {
    final habitsAsync = ref.watch(rewardHabitsProvider(_showArchived));
    return habitsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (habits) {
        if (habits.isEmpty) {
          return EmptyStateView(
            icon: Icons.celebration_rounded,
            title: 'No Reward Habits',
            subtitle:
                'Add reward activities like Gaming or YouTube with optional cost multipliers.',
            action: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.newRewardHabit),
              icon: const Icon(Icons.add),
              label: const Text('Create Reward Habit'),
            ),
          );
        }

        if (_showArchived) {
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: habits.length,
            itemBuilder: (context, index) => _rewardTile(habits[index], index),
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: habits.length,
          onReorder: (oldIndex, newIndex) =>
              _reorderReward(habits, oldIndex, newIndex),
          itemBuilder: (context, index) => _rewardTile(habits[index], index),
        );
      },
    );
  }

  Widget _goodTile(GoodHabit habit, int index) {
    final color = Color(habit.colorValue);
    return ListTile(
      key: ValueKey('good_${habit.id}'),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.16),
        child: Icon(AppIcons.resolve(habit.iconKey), color: color),
      ),
      title: Text(
        habit.name,
        style: habit.isArchived
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        '${habit.ratioDenominator}m habit = ${habit.ratioNumerator}m reward'
        '${habit.isArchived ? ' • Archived' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!habit.isArchived)
            IconButton(
              tooltip: 'Log session',
              icon: const Icon(Icons.play_circle_outline_rounded),
              onPressed: () => showLogHabitSheet(
                context,
                target: LogHabitTarget.good(habit),
              ),
            ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.editGoodHabit(habit.id)),
          ),
          if (!_showArchived)
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.drag_handle_rounded),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rewardTile(RewardHabit habit, int index) {
    final color = Color(habit.colorValue);
    return ListTile(
      key: ValueKey('reward_${habit.id}'),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.16),
        child: Icon(AppIcons.resolve(habit.iconKey), color: color),
      ),
      title: Text(
        habit.name,
        style: habit.isArchived
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        'Cost multiplier: ${habit.costMultiplier.toStringAsFixed(2)}x'
        '${habit.isArchived ? ' • Archived' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!habit.isArchived)
            IconButton(
              tooltip: 'Log reward',
              icon: const Icon(Icons.play_circle_outline_rounded),
              onPressed: () => showLogHabitSheet(
                context,
                target: LogHabitTarget.reward(habit),
              ),
            ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.editRewardHabit(habit.id)),
          ),
          if (!_showArchived)
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.drag_handle_rounded),
              ),
            ),
        ],
      ),
    );
  }

  void _reorderGood(List<GoodHabit> items, int oldIndex, int newIndex) {
    final updated = List<GoodHabit>.from(items);
    final adjustedNew = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final item = updated.removeAt(oldIndex);
    updated.insert(adjustedNew, item);
    ref
        .read(habitActionsControllerProvider.notifier)
        .reorderGoodHabits(updated.map((h) => h.id).toList());
  }

  void _reorderReward(List<RewardHabit> items, int oldIndex, int newIndex) {
    final updated = List<RewardHabit>.from(items);
    final adjustedNew = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final item = updated.removeAt(oldIndex);
    updated.insert(adjustedNew, item);
    ref
        .read(habitActionsControllerProvider.notifier)
        .reorderRewardHabits(updated.map((h) => h.id).toList());
  }
}
