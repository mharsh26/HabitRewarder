import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../../../state/ledger_providers.dart';

class LedgerFilterBar extends ConsumerWidget {
  const LedgerFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(ledgerFilterProvider);
    final notifier = ref.read(ledgerFilterProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: filter.typeFilter == null,
            onSelected: (_) => notifier.setTypeFilter(null),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Earned'),
            selected: filter.typeFilter == TransactionType.earn,
            onSelected: (_) => notifier.setTypeFilter(TransactionType.earn),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Spent'),
            selected: filter.typeFilter == TransactionType.spend,
            onSelected: (_) => notifier.setTypeFilter(TransactionType.spend),
          ),
          const SizedBox(width: 12),
          FilterChip(
            label: const Text('Show Undone'),
            selected: filter.includeUndone,
            onSelected: notifier.setIncludeUndone,
          ),
        ],
      ),
    );
  }
}
