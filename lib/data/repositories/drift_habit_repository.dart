import 'package:drift/drift.dart';
import '../../core/errors/domain_exceptions.dart';
import '../../core/utils/uuid_generator.dart';
import '../../domain/models/good_habit.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../domain/models/reward_habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../database/app_database.dart';
import '../mappers/drift_mappers.dart';

class DriftHabitRepository implements HabitRepository {
  final AppDatabase _db;
  final IdGenerator _generateId;
  final DateTime Function() _nowUtc;

  DriftHabitRepository(
    this._db, {
    IdGenerator generateId = generateUuid,
    DateTime Function()? nowUtc,
  })  : _generateId = generateId,
        _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  @override
  Stream<List<GoodHabit>> watchGoodHabits({bool includeArchived = false}) {
    return _db.habitsDao
        .watchGoodHabits(includeArchived: includeArchived)
        .map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  @override
  Stream<List<RewardHabit>> watchRewardHabits({bool includeArchived = false}) {
    return _db.habitsDao
        .watchRewardHabits(includeArchived: includeArchived)
        .map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  @override
  Future<GoodHabit?> getGoodHabitById(String id) async {
    final row = await _db.habitsDao.getGoodHabitById(id);
    return row?.toDomain();
  }

  @override
  Future<RewardHabit?> getRewardHabitById(String id) async {
    final row = await _db.habitsDao.getRewardHabitById(id);
    return row?.toDomain();
  }

  @override
  Future<GoodHabit> createGoodHabit({
    required String name,
    required String iconKey,
    required int colorValue,
    required int ratioNumerator,
    required int ratioDenominator,
  }) async {
    final trimmedName = _validateHabitName(name);
    _validateRatio(ratioNumerator, ratioDenominator);

    return _db.transaction(() async {
      final now = _nowUtc().toUtc();
      final sortOrder = await _db.habitsDao.getNextGoodHabitSortOrder();
      final habit = GoodHabit(
        id: _generateId(),
        name: trimmedName,
        iconKey: iconKey,
        colorValue: colorValue,
        ratioNumerator: ratioNumerator,
        ratioDenominator: ratioDenominator,
        sortOrder: sortOrder,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      );
      await _db.habitsDao.insertGoodHabit(habit.toCompanion());
      return habit;
    });
  }

  @override
  Future<GoodHabit> updateGoodHabit({
    required String id,
    required String name,
    required String iconKey,
    required int colorValue,
    required int ratioNumerator,
    required int ratioDenominator,
  }) async {
    final trimmedName = _validateHabitName(name);
    _validateRatio(ratioNumerator, ratioDenominator);

    return _db.transaction(() async {
      final existing = await _db.habitsDao.getGoodHabitById(id);
      if (existing == null) {
        throw HabitNotFoundException('Good habit "$id" not found.');
      }

      final now = _nowUtc().toUtc();
      final updated = existing.toDomain().copyWith(
            name: trimmedName,
            iconKey: iconKey,
            colorValue: colorValue,
            ratioNumerator: ratioNumerator,
            ratioDenominator: ratioDenominator,
            updatedAt: now,
          );
      await _db.habitsDao.updateGoodHabit(id, updated.toCompanion());
      return updated;
    });
  }

  @override
  Future<void> setGoodHabitArchived(String id, {required bool archived}) {
    return _db.transaction(() async {
      final existing = await _db.habitsDao.getGoodHabitById(id);
      if (existing == null) {
        throw HabitNotFoundException('Good habit "$id" not found.');
      }
      final now = _nowUtc().toUtc();
      await _db.habitsDao.updateGoodHabit(
        id,
        GoodHabitsCompanion(
          isArchived: Value(archived),
          archivedAt: Value(archived ? now : null),
          updatedAt: Value(now),
        ),
      );
      if (archived) {
        final activeTimer = await _db.timersDao.getActiveTimer();
        if (activeTimer != null &&
            activeTimer.type == TransactionType.earn &&
            activeTimer.goodHabitId == id) {
          await _db.timersDao.clearActiveTimer();
        }
      }
    });
  }

  @override
  Future<void> reorderGoodHabits(List<String> orderedIds) {
    return _db.habitsDao.reorderGoodHabits(orderedIds, _nowUtc().toUtc());
  }

  @override
  Future<RewardHabit> createRewardHabit({
    required String name,
    required String iconKey,
    required int colorValue,
    double costMultiplier = 1.0,
  }) async {
    final trimmedName = _validateHabitName(name);
    _validateMultiplier(costMultiplier);

    return _db.transaction(() async {
      final now = _nowUtc().toUtc();
      final sortOrder = await _db.habitsDao.getNextRewardHabitSortOrder();
      final habit = RewardHabit(
        id: _generateId(),
        name: trimmedName,
        iconKey: iconKey,
        colorValue: colorValue,
        costMultiplier: costMultiplier,
        sortOrder: sortOrder,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      );
      await _db.habitsDao.insertRewardHabit(habit.toCompanion());
      return habit;
    });
  }

  @override
  Future<RewardHabit> updateRewardHabit({
    required String id,
    required String name,
    required String iconKey,
    required int colorValue,
    required double costMultiplier,
  }) async {
    final trimmedName = _validateHabitName(name);
    _validateMultiplier(costMultiplier);

    return _db.transaction(() async {
      final existing = await _db.habitsDao.getRewardHabitById(id);
      if (existing == null) {
        throw HabitNotFoundException('Reward habit "$id" not found.');
      }

      final now = _nowUtc().toUtc();
      final updated = existing.toDomain().copyWith(
            name: trimmedName,
            iconKey: iconKey,
            colorValue: colorValue,
            costMultiplier: costMultiplier,
            updatedAt: now,
          );
      await _db.habitsDao.updateRewardHabit(id, updated.toCompanion());
      return updated;
    });
  }

  @override
  Future<void> setRewardHabitArchived(String id, {required bool archived}) {
    return _db.transaction(() async {
      final existing = await _db.habitsDao.getRewardHabitById(id);
      if (existing == null) {
        throw HabitNotFoundException('Reward habit "$id" not found.');
      }
      final now = _nowUtc().toUtc();
      await _db.habitsDao.updateRewardHabit(
        id,
        RewardHabitsCompanion(
          isArchived: Value(archived),
          archivedAt: Value(archived ? now : null),
          updatedAt: Value(now),
        ),
      );
      if (archived) {
        final activeTimer = await _db.timersDao.getActiveTimer();
        if (activeTimer != null &&
            activeTimer.type == TransactionType.spend &&
            activeTimer.rewardHabitId == id) {
          await _db.timersDao.clearActiveTimer();
        }
      }
    });
  }

  @override
  Future<void> reorderRewardHabits(List<String> orderedIds) {
    return _db.habitsDao.reorderRewardHabits(orderedIds, _nowUtc().toUtc());
  }

  String _validateHabitName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw const InvalidHabitInputException(
        'Habit name must be between 1 and 80 characters.',
      );
    }
    return trimmed;
  }

  void _validateRatio(int numerator, int denominator) {
    if (numerator <= 0 || denominator <= 0) {
      throw const InvalidRatioException(
        'Conversion ratio values must be greater than zero.',
      );
    }
  }

  void _validateMultiplier(double multiplier) {
    if (!multiplier.isFinite || multiplier <= 0) {
      throw const InvalidMultiplierException(
        'Cost multiplier must be a finite number greater than zero.',
      );
    }
  }
}
