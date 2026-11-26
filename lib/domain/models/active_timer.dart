import 'package:equatable/equatable.dart';
import 'ledger_transaction.dart';

/// Persisted live timer state backed by UTC timestamps so elapsed time survives
/// app backgrounding or termination across Android and iOS without background timers.
class ActiveTimer extends Equatable {
  final TransactionType type;
  final String habitId;
  final String habitNameSnapshot;
  final String iconKey;
  final int colorValue;

  /// Effective ratio (conversionRatio for earn, costMultiplier for spend).
  final double ratio;

  final DateTime startedAt;
  final DateTime? lastResumedAt;
  final int accumulatedSeconds;
  final bool isPaused;

  const ActiveTimer({
    required this.type,
    required this.habitId,
    required this.habitNameSnapshot,
    required this.iconKey,
    required this.colorValue,
    required this.ratio,
    required this.startedAt,
    required this.lastResumedAt,
    required this.accumulatedSeconds,
    required this.isPaused,
  });

  /// Computes total elapsed seconds at [nowUtc], clamping against minor clock skew.
  int elapsedSecondsAt(DateTime nowUtc) {
    if (isPaused || lastResumedAt == null) {
      return accumulatedSeconds;
    }
    final runningDelta =
        nowUtc.toUtc().difference(lastResumedAt!.toUtc()).inSeconds;
    return accumulatedSeconds + (runningDelta < 0 ? 0 : runningDelta);
  }

  @override
  List<Object?> get props => [
        type,
        habitId,
        habitNameSnapshot,
        iconKey,
        colorValue,
        ratio,
        startedAt,
        lastResumedAt,
        accumulatedSeconds,
        isPaused,
      ];
}
