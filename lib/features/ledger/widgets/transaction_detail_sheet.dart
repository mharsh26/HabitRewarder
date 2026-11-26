import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../domain/models/ledger_entry_view.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../../../state/ledger_providers.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required LedgerEntryView entry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TransactionDetailSheet(entry: entry),
  );
}

class TransactionDetailSheet extends ConsumerWidget {
  final LedgerEntryView entry;

  const TransactionDetailSheet({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tx = entry.transaction;
    final isEarn = tx.type == TransactionType.earn;
    final isBusy = ref.watch(loggingControllerProvider).isLoading;

    final badgeColor = entry.colorValue != null
        ? Color(entry.colorValue!)
        : (isEarn ? AppTheme.positiveGreenFill : AppTheme.negativeRedFill);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: badgeColor.withValues(alpha: 0.16),
                child: Icon(AppIcons.resolve(entry.iconKey), color: badgeColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.habitNameSnapshot,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      isEarn ? 'Good Habit Earned' : 'Reward Habit Spent',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                DurationFormatter.formatSigned(tx.balanceDeltaSeconds),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: tx.isUndone
                      ? theme.colorScheme.onSurfaceVariant
                      : (isEarn
                          ? AppTheme.positiveGreenFill
                          : AppTheme.negativeRedFill),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _detailRow('Logged Duration', DurationFormatter.formatUnsigned(tx.loggedSeconds)),
          _detailRow('Applied Ratio', '${tx.appliedRatio.toStringAsFixed(4)}x'),
          _detailRow('Occurred At', DateFormatter.formatFullDateTime(tx.occurredAt)),
          _detailRow('Recorded At', DateFormatter.formatFullDateTime(tx.createdAt)),
          if (tx.note != null) _detailRow('Note', tx.note!),
          if (tx.isUndone && tx.undoneAt != null)
            _detailRow('Undone At', DateFormatter.formatFullDateTime(tx.undoneAt!)),
          _detailRow('Transaction ID', tx.id),
          const SizedBox(height: 16),
          if (!tx.isUndone)
            FilledButton.tonalIcon(
              onPressed: isBusy
                  ? null
                  : () async {
                      final undone = await ref
                          .read(loggingControllerProvider.notifier)
                          .undoTransaction(tx.id);
                      if (undone != null && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Undo This Transaction'),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'This transaction has been undone and is excluded from the Reward Balance.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
