import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/utils/json_converters.dart';

part 'good_habit.g.dart';

/// A productive habit that earns reward seconds at a custom conversion ratio.
@JsonSerializable()
class GoodHabit extends Equatable {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;

  /// Reward credit units earned per [ratioDenominator] units of habit duration.
  /// Example: 60 mins of Good Habit = 20 mins reward -> numerator=20, denominator=60.
  final int ratioNumerator;
  final int ratioDenominator;

  final int sortOrder;
  final bool isArchived;

  @UtcDateTimeConverter()
  final DateTime createdAt;

  @UtcDateTimeConverter()
  final DateTime updatedAt;

  @NullableUtcDateTimeConverter()
  final DateTime? archivedAt;

  const GoodHabit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.ratioNumerator,
    required this.ratioDenominator,
    this.sortOrder = 0,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  /// Effective conversion multiplier applied to logged seconds.
  double get conversionRatio => ratioNumerator / ratioDenominator;

  factory GoodHabit.fromJson(Map<String, dynamic> json) =>
      _$GoodHabitFromJson(json);

  Map<String, dynamic> toJson() => _$GoodHabitToJson(this);

  GoodHabit copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    int? ratioNumerator,
    int? ratioDenominator,
    int? sortOrder,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
  }) {
    return GoodHabit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      ratioNumerator: ratioNumerator ?? this.ratioNumerator,
      ratioDenominator: ratioDenominator ?? this.ratioDenominator,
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
        ratioNumerator,
        ratioDenominator,
        sortOrder,
        isArchived,
        createdAt,
        updatedAt,
        archivedAt,
      ];
}
