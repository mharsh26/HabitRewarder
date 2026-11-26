import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_rewarder/core/errors/domain_exceptions.dart';
import 'package:habit_rewarder/domain/models/backup_payload.dart';
import 'package:habit_rewarder/domain/models/good_habit.dart';
import 'package:habit_rewarder/domain/models/ledger_transaction.dart';
import 'package:habit_rewarder/domain/models/reward_habit.dart';
import 'package:habit_rewarder/domain/services/backup_validator.dart';

void main() {
  const validator = BackupValidator();

  BackupPayload buildSamplePayload() {
    final baseTime = DateTime.utc(2026, 11, 24, 12, 0, 0);
    return BackupPayload(
      schemaVersion: 1,
      exportedAt: baseTime,
      goodHabits: [
        GoodHabit(
          id: 'good-1',
          name: 'Reading',
          iconKey: 'book',
          colorValue: 0xFF2E7D32,
          ratioNumerator: 20,
          ratioDenominator: 60,
          createdAt: baseTime,
          updatedAt: baseTime,
        ),
      ],
      rewardHabits: [
        RewardHabit(
          id: 'reward-1',
          name: 'Gaming',
          iconKey: 'gamepad',
          colorValue: 0xFFD81B60,
          costMultiplier: 1.5,
          createdAt: baseTime,
          updatedAt: baseTime,
        ),
      ],
      transactions: [
        LedgerTransaction(
          id: 'tx-1',
          type: TransactionType.earn,
          habitId: 'good-1',
          habitNameSnapshot: 'Reading',
          loggedSeconds: 3600,
          balanceDeltaSeconds: 1200,
          appliedRatio: 20 / 60,
          occurredAt: baseTime,
          createdAt: baseTime,
        ),
        LedgerTransaction(
          id: 'tx-2',
          type: TransactionType.spend,
          habitId: 'reward-1',
          habitNameSnapshot: 'Gaming',
          loggedSeconds: 1200,
          balanceDeltaSeconds: -1800,
          appliedRatio: 1.5,
          occurredAt: baseTime.add(const Duration(hours: 1)),
          createdAt: baseTime.add(const Duration(hours: 1)),
        ),
      ],
    );
  }

  test('BackupPayload survives full cross-platform JSON round-trip', () {
    final payload = buildSamplePayload();
    final encoded = jsonEncode(payload.toJson());
    final preview = validator.parseAndValidate(encoded);

    expect(preview.payload, payload);
    expect(preview.activeTransactionCount, 2);
    expect(preview.undoneTransactionCount, 0);
    expect(preview.resultingBalanceSeconds, -600);
    expect(preview.exportedAt.isUtc, isTrue);
  });

  test('omitted RewardHabit costMultiplier defaults to 1.0', () {
    final jsonMap = buildSamplePayload().toJson();
    final rewardList = jsonMap['rewardHabits'] as List<dynamic>;
    (rewardList.first as Map<String, dynamic>).remove('costMultiplier');

    final preview = validator.parseAndValidate(jsonEncode(jsonMap));
    expect(preview.payload.rewardHabits.first.costMultiplier, 1.0);
  });

  test('rejects unsupported future schemaVersion', () {
    final jsonMap = buildSamplePayload().toJson();
    jsonMap['schemaVersion'] = 99;

    expect(
      () => validator.parseAndValidate(jsonEncode(jsonMap)),
      throwsA(isA<UnsupportedBackupVersionException>()),
    );
  });

  test('rejects orphaned transaction referencing missing habitId', () {
    final payload = buildSamplePayload();
    final broken = BackupPayload(
      schemaVersion: payload.schemaVersion,
      exportedAt: payload.exportedAt,
      goodHabits: const [],
      rewardHabits: payload.rewardHabits,
      transactions: payload.transactions,
    );

    expect(
      () => validator.validatePayload(broken),
      throwsA(isA<BackupIntegrityException>()),
    );
  });
}
