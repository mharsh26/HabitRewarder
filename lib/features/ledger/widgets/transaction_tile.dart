import 'package:flutter/material.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../domain/models/ledger_entry_view.dart';
import '../../../domain/models/ledger_transaction.dart';

class TransactionTile extends StatelessWidget {
  final LedgerEntryView entry;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tx = entry.transaction;
    final isEarn = tx.type == TransactionType.earn;
    final accentColor = entry.colorValue != null
        ? Color(entry.colorValue!)
        : (isEarn ? AppTheme.positiveGreenFill : AppTheme.negativeRedFill);
    final deltaColor = tx.isUndone
        ? theme.colorScheme.onSurfaceVariant
        : (isEarn ? AppTheme.positiveGreenFill : AppTheme.negativeRedFill);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: accentColor.withValues(alpha: tx.isUndone ? 0.08 : 0.16),
        child: Icon(
          AppIcons.resolve(entry.iconKey),
          color: tx.isUndone
              ? theme.colorScheme.onSurfaceVariant
              : accentColor,
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              tx.habitNameSnapshot,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                decoration: tx.isUndone ? TextDecoration.lineThrough : null,
                color: tx.isUndone ? theme.colorScheme.onSurfaceVariant : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (tx.isUndone) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'UNDONE',
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${DateFormatter.formatTime24(tx.occurredAt)} • '
        'Logged ${DurationFormatter.formatUnsigned(tx.loggedSeconds)} '
        '(${tx.appliedRatio.toStringAsFixed(2)}x)',
      ),
      trailing: Text(
        DurationFormatter.formatSigned(tx.balanceDeltaSeconds),
        style: theme.textTheme.titleMedium?.copyWith(
          color: deltaColor,
          fontWeight: FontWeight.w700,
          decoration: tx.isUndone ? TextDecoration.lineThrough : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
