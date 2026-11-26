import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../state/backup_providers.dart';

class RestorePreviewPage extends ConsumerWidget {
  const RestorePreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupState = ref.watch(backupControllerProvider);
    final theme = Theme.of(context);

    if (backupState is BackupBusy) {
      return Scaffold(
        appBar: AppBar(title: const Text('Restore Preview')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(backupState.label),
            ],
          ),
        ),
      );
    }

    if (backupState is! BackupPreviewReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('Restore Preview')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No backup file loaded for preview.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      );
    }

    final preview = backupState.preview;
    final isNegative = preview.resultingBalanceSeconds < 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Restore Preview')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isNegative
                  ? AppTheme.negativeRedFill
                  : AppTheme.positiveGreenFill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resulting Reward Balance',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  DurationFormatter.formatSigned(
                    preview.resultingBalanceSeconds,
                  ),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _row('Schema Version', 'v${preview.schemaVersion}'),
                const Divider(height: 1),
                _row(
                  'Exported At',
                  DateFormatter.formatFullDateTime(preview.exportedAt),
                ),
                const Divider(height: 1),
                _row('Good Habits', '${preview.goodHabitCount}'),
                const Divider(height: 1),
                _row('Reward Habits', '${preview.rewardHabitCount}'),
                const Divider(height: 1),
                _row(
                  'Active Transactions',
                  '${preview.activeTransactionCount}',
                ),
                const Divider(height: 1),
                _row(
                  'Undone Transactions',
                  '${preview.undoneTransactionCount}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Replace All: Restoring will atomically replace all existing local '
              'habits, transactions, and any running timer with this backup.',
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              final result = await ref
                  .read(backupControllerProvider.notifier)
                  .confirmReplaceAllRestore();
              if (result != null && context.mounted) {
                context.pop();
              }
            },
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Replace All & Restore'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              ref.read(backupControllerProvider.notifier).resetState();
              context.pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
