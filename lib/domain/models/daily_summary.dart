import 'package:equatable/equatable.dart';

/// Aggregated reward earnings and spending for a single local calendar day.
class DailySummary extends Equatable {
  final int earnedSeconds;
  final int spentSeconds;

  const DailySummary({
    required this.earnedSeconds,
    required this.spentSeconds,
  });

  static const DailySummary empty = DailySummary(
    earnedSeconds: 0,
    spentSeconds: 0,
  );

  int get netSeconds => earnedSeconds - spentSeconds;

  @override
  List<Object?> get props => [earnedSeconds, spentSeconds];
}
