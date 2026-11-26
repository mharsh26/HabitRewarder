import 'dart:convert';
import 'package:json_annotation/json_annotation.dart';
import '../../core/errors/domain_exceptions.dart';
import '../models/backup_payload.dart';
import '../models/ledger_transaction.dart';

/// Validates cross-platform JSON backups before any database mutation occurs.
class BackupValidator {
  const BackupValidator();

  /// Decodes raw UTF-8 JSON and validates schema version, uniqueness,
  /// foreign-key integrity, and domain invariants.
  BackupPreview parseAndValidate(String rawJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw InvalidBackupFormatException('Invalid JSON syntax: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const InvalidBackupFormatException(
        'Backup root must be a JSON object.',
      );
    }

    final BackupPayload payload;
    try {
      payload = BackupPayload.fromJson(decoded);
    } on CheckedFromJsonException catch (e) {
      throw InvalidBackupFormatException(
        'Invalid field "${e.key ?? 'unknown'}": ${e.message}',
      );
    } on Object catch (e) {
      throw InvalidBackupFormatException('Malformed backup payload: $e');
    }

    return validatePayload(payload);
  }

  /// Validates an in-memory [BackupPayload] and produces a [BackupPreview].
  BackupPreview validatePayload(BackupPayload payload) {
    if (payload.schemaVersion < 1) {
      throw InvalidBackupFormatException(
        'Invalid schemaVersion ${payload.schemaVersion}; must be >= 1.',
      );
    }
    if (payload.schemaVersion > BackupPayload.currentSchemaVersion) {
      throw UnsupportedBackupVersionException(
        foundVersion: payload.schemaVersion,
        maxSupportedVersion: BackupPayload.currentSchemaVersion,
      );
    }

    final goodIds = _collectUniqueIds(
      payload.goodHabits.map((h) => h.id),
      entityLabel: 'goodHabits',
    );
    final rewardIds = _collectUniqueIds(
      payload.rewardHabits.map((h) => h.id),
      entityLabel: 'rewardHabits',
    );
    _collectUniqueIds(
      payload.transactions.map((t) => t.id),
      entityLabel: 'transactions',
    );

    for (final habit in payload.goodHabits) {
      if (habit.name.trim().isEmpty) {
        throw BackupIntegrityException(
          'Good habit "${habit.id}" has an empty name.',
        );
      }
      if (habit.ratioNumerator <= 0 || habit.ratioDenominator <= 0) {
        throw BackupIntegrityException(
          'Good habit "${habit.name}" has an invalid conversion ratio.',
        );
      }
    }

    for (final habit in payload.rewardHabits) {
      if (habit.name.trim().isEmpty) {
        throw BackupIntegrityException(
          'Reward habit "${habit.id}" has an empty name.',
        );
      }
      if (!habit.costMultiplier.isFinite || habit.costMultiplier <= 0) {
        throw BackupIntegrityException(
          'Reward habit "${habit.name}" has an invalid cost multiplier.',
        );
      }
    }

    var activeCount = 0;
    var undoneCount = 0;
    var balanceSeconds = 0;

    for (final tx in payload.transactions) {
      if (tx.loggedSeconds <= 0) {
        throw BackupIntegrityException(
          'Transaction "${tx.id}" must have loggedSeconds > 0.',
        );
      }
      if (!tx.appliedRatio.isFinite || tx.appliedRatio <= 0) {
        throw BackupIntegrityException(
          'Transaction "${tx.id}" has an invalid appliedRatio.',
        );
      }

      if (tx.type == TransactionType.earn) {
        if (!goodIds.contains(tx.habitId)) {
          throw BackupIntegrityException(
            'Earn transaction "${tx.id}" references missing goodHabit "${tx.habitId}".',
          );
        }
        if (tx.balanceDeltaSeconds < 0) {
          throw BackupIntegrityException(
            'Earn transaction "${tx.id}" cannot have a negative balanceDeltaSeconds.',
          );
        }
      } else {
        if (!rewardIds.contains(tx.habitId)) {
          throw BackupIntegrityException(
            'Spend transaction "${tx.id}" references missing rewardHabit "${tx.habitId}".',
          );
        }
        if (tx.balanceDeltaSeconds > 0) {
          throw BackupIntegrityException(
            'Spend transaction "${tx.id}" cannot have a positive balanceDeltaSeconds.',
          );
        }
      }

      if (tx.isUndone && tx.undoneAt == null) {
        throw BackupIntegrityException(
          'Undone transaction "${tx.id}" is missing undoneAt timestamp.',
        );
      }
      if (!tx.isUndone && tx.undoneAt != null) {
        throw BackupIntegrityException(
          'Active transaction "${tx.id}" cannot have an undoneAt timestamp.',
        );
      }

      if (tx.isUndone) {
        undoneCount++;
      } else {
        activeCount++;
        balanceSeconds += tx.balanceDeltaSeconds;
      }
    }

    return BackupPreview(
      payload: payload,
      activeTransactionCount: activeCount,
      undoneTransactionCount: undoneCount,
      resultingBalanceSeconds: balanceSeconds,
    );
  }

  Set<String> _collectUniqueIds(
    Iterable<String> ids, {
    required String entityLabel,
  }) {
    final seen = <String>{};
    for (final id in ids) {
      if (id.trim().isEmpty) {
        throw BackupIntegrityException(
          'Entry in $entityLabel has an empty id.',
        );
      }
      if (!seen.add(id)) {
        throw BackupIntegrityException(
          'Duplicate id "$id" found in $entityLabel.',
        );
      }
    }
    return seen;
  }
}
