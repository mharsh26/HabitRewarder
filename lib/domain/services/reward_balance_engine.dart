import '../../core/errors/domain_exceptions.dart';
import '../models/ledger_transaction.dart';

/// Pure Dart calculation engine for Reward Balance earn/spend arithmetic.
///
/// All durations and balances are represented internally in integer seconds to
/// avoid floating-point rounding drift across partial hours.
class RewardBalanceEngine {
  const RewardBalanceEngine();

  /// Computes reward seconds earned from logging a Good Habit:
  /// `(logged_seconds * ratio).round()`.
  int calculateEarnedSeconds({
    required int loggedSeconds,
    required int ratioNumerator,
    required int ratioDenominator,
  }) {
    _validateLoggedSeconds(loggedSeconds);
    if (ratioNumerator <= 0 || ratioDenominator <= 0) {
      throw const InvalidRatioException(
        'Conversion ratio numerator and denominator must be greater than zero.',
      );
    }
    final ratio = ratioNumerator / ratioDenominator;
    return (loggedSeconds * ratio).round();
  }

  /// Computes reward seconds deducted from logging a Reward Habit:
  /// `(logged_seconds * cost_multiplier).round()`.
  ///
  /// Returns a non-negative magnitude; the ledger records `-result` as the delta.
  int calculateSpentSeconds({
    required int loggedSeconds,
    required double costMultiplier,
  }) {
    _validateLoggedSeconds(loggedSeconds);
    if (!costMultiplier.isFinite || costMultiplier <= 0) {
      throw const InvalidMultiplierException(
        'Cost multiplier must be a finite number greater than zero.',
      );
    }
    return (loggedSeconds * costMultiplier).round();
  }

  /// Computes the signed balance delta (`+` for earn, `-` for spend) for a
  /// given [type], [loggedSeconds], and effective [ratio].
  int calculatePreviewDelta({
    required TransactionType type,
    required int loggedSeconds,
    required double ratio,
  }) {
    if (loggedSeconds <= 0) return 0;
    final magnitude = (loggedSeconds * ratio).round();
    return type == TransactionType.earn ? magnitude : -magnitude;
  }

  /// Computes the projected unified balance after applying [deltaSeconds].
  /// Negative resulting balances are permitted (overdraft allowed).
  int projectBalance({
    required int currentBalanceSeconds,
    required int deltaSeconds,
  }) {
    return currentBalanceSeconds + deltaSeconds;
  }

  void _validateLoggedSeconds(int loggedSeconds) {
    if (loggedSeconds <= 0) {
      throw const InvalidDurationException(
        'Logged duration must be greater than 0 seconds.',
      );
    }
  }
}
