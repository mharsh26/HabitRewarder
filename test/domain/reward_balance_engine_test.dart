import 'package:flutter_test/flutter_test.dart';
import 'package:habit_rewarder/core/errors/domain_exceptions.dart';
import 'package:habit_rewarder/domain/models/ledger_transaction.dart';
import 'package:habit_rewarder/domain/services/reward_balance_engine.dart';

void main() {
  const engine = RewardBalanceEngine();

  group('RewardBalanceEngine.calculateEarnedSeconds', () {
    test('calculates exact and partial-hour durations in integer seconds', () {
      // 60 mins Good Habit = 20 mins Reward Credit (ratio = 1/3)
      expect(
        engine.calculateEarnedSeconds(
          loggedSeconds: 3600,
          ratioNumerator: 20,
          ratioDenominator: 60,
        ),
        1200,
      );

      // 45 mins = 2700s -> 900s (15 mins)
      expect(
        engine.calculateEarnedSeconds(
          loggedSeconds: 2700,
          ratioNumerator: 20,
          ratioDenominator: 60,
        ),
        900,
      );

      // 10s * (20/60) = 3.333... -> rounds to 3s
      expect(
        engine.calculateEarnedSeconds(
          loggedSeconds: 10,
          ratioNumerator: 20,
          ratioDenominator: 60,
        ),
        3,
      );

      // 2s * (20/60) = 0.666... -> rounds to 1s
      expect(
        engine.calculateEarnedSeconds(
          loggedSeconds: 2,
          ratioNumerator: 20,
          ratioDenominator: 60,
        ),
        1,
      );
    });

    test('throws on non-positive duration or ratio', () {
      expect(
        () => engine.calculateEarnedSeconds(
          loggedSeconds: 0,
          ratioNumerator: 20,
          ratioDenominator: 60,
        ),
        throwsA(isA<InvalidDurationException>()),
      );
      expect(
        () => engine.calculateEarnedSeconds(
          loggedSeconds: 60,
          ratioNumerator: 0,
          ratioDenominator: 60,
        ),
        throwsA(isA<InvalidRatioException>()),
      );
    });
  });

  group('RewardBalanceEngine.calculateSpentSeconds', () {
    test('applies default 1.0 and custom cost multipliers', () {
      expect(
        engine.calculateSpentSeconds(loggedSeconds: 1800, costMultiplier: 1.0),
        1800,
      );
      expect(
        engine.calculateSpentSeconds(loggedSeconds: 900, costMultiplier: 1.5),
        1350,
      );
      expect(
        engine.calculateSpentSeconds(loggedSeconds: 3, costMultiplier: 0.5),
        2, // 1.5 rounds to 2
      );
    });

    test('throws on invalid multiplier', () {
      expect(
        () => engine.calculateSpentSeconds(
          loggedSeconds: 60,
          costMultiplier: 0,
        ),
        throwsA(isA<InvalidMultiplierException>()),
      );
    });
  });

  group('Overdraft & preview calculations', () {
    test('allows negative projected balance when spending past zero', () {
      final delta = engine.calculatePreviewDelta(
        type: TransactionType.spend,
        loggedSeconds: 1800,
        ratio: 1.0,
      );
      expect(delta, -1800);
      expect(
        engine.projectBalance(
          currentBalanceSeconds: 600,
          deltaSeconds: delta,
        ),
        -1200,
      );
    });
  });
}
