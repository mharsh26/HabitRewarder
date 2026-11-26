import '../models/good_habit.dart';
import '../models/reward_habit.dart';

abstract interface class HabitRepository {
  Stream<List<GoodHabit>> watchGoodHabits({bool includeArchived = false});
  Stream<List<RewardHabit>> watchRewardHabits({bool includeArchived = false});

  Future<GoodHabit?> getGoodHabitById(String id);
  Future<RewardHabit?> getRewardHabitById(String id);

  Future<GoodHabit> createGoodHabit({
    required String name,
    required String iconKey,
    required int colorValue,
    required int ratioNumerator,
    required int ratioDenominator,
  });

  Future<GoodHabit> updateGoodHabit({
    required String id,
    required String name,
    required String iconKey,
    required int colorValue,
    required int ratioNumerator,
    required int ratioDenominator,
  });

  Future<void> setGoodHabitArchived(String id, {required bool archived});
  Future<void> reorderGoodHabits(List<String> orderedIds);

  Future<RewardHabit> createRewardHabit({
    required String name,
    required String iconKey,
    required int colorValue,
    double costMultiplier = 1.0,
  });

  Future<RewardHabit> updateRewardHabit({
    required String id,
    required String name,
    required String iconKey,
    required int colorValue,
    required double costMultiplier,
  });

  Future<void> setRewardHabitArchived(String id, {required bool archived});
  Future<void> reorderRewardHabits(List<String> orderedIds);
}
