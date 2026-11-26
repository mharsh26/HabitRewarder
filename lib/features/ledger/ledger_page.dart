import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../domain/models/ledger_entry_view.dart';
import '../../../state/ledger_providers.dart';
import 'widgets/ledger_filter_bar.dart';
import 'widgets/transaction_detail_sheet.dart';
import 'widgets/transaction_tile.dart';

class LedgerPage extends ConsumerWidget {
  const LedgerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(ledgerHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction Ledger')),
      body: Column(
        children: [
          const LedgerFilterBar(),
          const Divider(height: 1),
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (entries) {
                if (entries.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.receipt_long_rounded,
                    title: 'No Transactions Yet',
                    subtitle:
                        'Every Good Habit earned and Reward Habit spent is logged here with full undo history.',
                  );
                }
                return _buildGroupedList(context, entries);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    List<LedgerEntryView> entries,
  ) {
    final items = <Widget>[];
    String? currentHeader;

    for (final entry in entries) {
      final header = DateFormatter.formatDayHeader(entry.transaction.occurredAt);
      if (header != currentHeader) {
        currentHeader = header;
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              header,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        );
      }
      items.add(
        TransactionTile(
          entry: entry,
          onTap: () => showTransactionDetailSheet(context, entry: entry),
        ),
      );
    }

    return ListView(children: items);
  }
}
