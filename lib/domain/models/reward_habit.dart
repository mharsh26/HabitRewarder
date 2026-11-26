import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/utils/json_converters.dart';

part 'reward_habit.g.dart';

/// A leisure/reward activity that deducts from the unified Reward Balance.
@JsonSerializable()
class RewardHabit extends Equatable {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;

  /// Cost multiplier applied per second of reward activity (defaults to 1.0 = 1:1).
  @JsonKey(defaultValue: 1.0)
  final double costMultiplier;

  final int sortOrder;
  final bool isArchived;

  @UtcDateTimeConverter()
  final DateTime createdAt;

  @UtcDateTimeConverter()
  final DateTime updatedAt;

  @NullableUtcDateTimeConverter()
  final DateTime? archivedAt;

  const RewardHabit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    this.costMultiplier = 1.0,
    this.sortOrder = 0,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  factory RewardHabit.fromJson(Map<String, dynamic> json) =>
      _$RewardHabitFromJson(json);

  Map<String, dynamic> toJson() => _$RewardHabitToJson(this);

  RewardHabit copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    double? costMultiplier,
    int? sortOrder,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
  }) {
    return RewardHabit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      costMultiplier: costMultiplier ?? this.costMultiplier,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        iconKey,
        colorValue,
        costMultiplier,
        sortOrder,
        isArchived,
        createdAt,
        updatedAt,
        archivedAt,
      ];
}
