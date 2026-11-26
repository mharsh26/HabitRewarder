import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/good_habit.dart';
import '../domain/models/reward_habit.dart';
import 'database_providers.dart';

final goodHabitsProvider =
    StreamProvider.family<List<GoodHabit>, bool>((ref, includeArchived) {
  return ref
      .watch(habitRepositoryProvider)
      .watchGoodHabits(includeArchived: includeArchived);
});

final rewardHabitsProvider =
    StreamProvider.family<List<RewardHabit>, bool>((ref, includeArchived) {
  return ref
      .watch(habitRepositoryProvider)
      .watchRewardHabits(includeArchived: includeArchived);
});

final goodHabitByIdProvider =
    FutureProvider.autoDispose.family<GoodHabit?, String>((ref, id) {
  return ref.watch(habitRepositoryProvider).getGoodHabitById(id);
});

final rewardHabitByIdProvider =
    FutureProvider.autoDispose.family<RewardHabit?, String>((ref, id) {
  return ref.watch(habitRepositoryProvider).getRewardHabitById(id);
});

final habitActionsControllerProvider =
    AsyncNotifierProvider<HabitActionsController, void>(
  HabitActionsController.new,
);

class HabitActionsController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<GoodHabit?> saveGoodHabit({
    String? existingId,
    required String name,
    required String iconKey,
    required int colorValue,
    required int ratioNumerator,
    required int ratioDenominator,
  }) async {
    state = const AsyncLoading();
    GoodHabit? saved;
    state = await AsyncValue.guard(() async {
      final repo = ref.read(habitRepositoryProvider);
      if (existingId == null) {
        saved = await repo.createGoodHabit(
          name: name,
          iconKey: iconKey,
          colorValue: colorValue,
          ratioNumerator: ratioNumerator,
          ratioDenominator: ratioDenominator,
        );
      } else {
        saved = await repo.updateGoodHabit(
          id: existingId,
          name: name,
          iconKey: iconKey,
          colorValue: colorValue,
          ratioNumerator: ratioNumerator,
          ratioDenominator: ratioDenominator,
        );
      }
    });
    return saved;
  }

  Future<RewardHabit?> saveRewardHabit({
    String? existingId,
    required String name,
    required String iconKey,
    required int colorValue,
    required double costMultiplier,
  }) async {
    state = const AsyncLoading();
    RewardHabit? saved;
    state = await AsyncValue.guard(() async {
      final repo = ref.read(habitRepositoryProvider);
      if (existingId == null) {
        saved = await repo.createRewardHabit(
          name: name,
          iconKey: iconKey,
          colorValue: colorValue,
          costMultiplier: costMultiplier,
        );
      } else {
        saved = await repo.updateRewardHabit(
          id: existingId,
          name: name,
          iconKey: iconKey,
          colorValue: colorValue,
          costMultiplier: costMultiplier,
        );
      }
    });
    return saved;
  }

  Future<void> setGoodHabitArchived(String id, {required bool archived}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      return ref
          .read(habitRepositoryProvider)
          .setGoodHabitArchived(id, archived: archived);
    });
  }

  Future<void> setRewardHabitArchived(
    String id, {
    required bool archived,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      return ref
          .read(habitRepositoryProvider)
          .setRewardHabitArchived(id, archived: archived);
    });
  }

  Future<void> reorderGoodHabits(List<String> orderedIds) {
    return ref.read(habitRepositoryProvider).reorderGoodHabits(orderedIds);
  }

  Future<void> reorderRewardHabits(List<String> orderedIds) {
    return ref.read(habitRepositoryProvider).reorderRewardHabits(orderedIds);
  }
}
