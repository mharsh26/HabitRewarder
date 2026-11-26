import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/app_routes.dart';
import '../../state/backup_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupState = ref.watch(backupControllerProvider);
    final isBusy = backupState is BackupBusy;

    ref.listen<BackupState>(backupControllerProvider, (prev, next) {
      if (next is BackupError && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(next.message)),
          );
      } else if (next is BackupRestored && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Restored ${next.result.goodHabitsRestored} good habits, '
                '${next.result.rewardHabitsRestored} reward habits, and '
                '${next.result.transactionsRestored} transactions.',
              ),
            ),
          );
        ref.read(backupControllerProvider.notifier).resetState();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cross-Platform JSON Backup',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Exports all Good Habits, Reward Habits, and Transaction Ledger '
                    'entries in a versioned UTC JSON envelope (schema v1). Export on '
                    'Android and restore seamlessly on iOS, or vice versa.',
                  ),
                  const SizedBox(height: 16),
                  Builder(
                    builder: (buttonContext) => FilledButton.icon(
                      onPressed: isBusy
                          ? null
                          : () {
                              final box = buttonContext.findRenderObject()
                                  as RenderBox?;
                              final origin = box == null
                                  ? null
                                  : (box.localToGlobal(Offset.zero) & box.size);
                              ref
                                  .read(backupControllerProvider.notifier)
                                  .exportAndShareBackup(
                                    sharePositionOrigin: origin,
                                  );
                            },
                      icon: const Icon(Icons.upload_file_rounded),
                      label: const Text('Export JSON Backup'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () async {
                            final ready = await ref
                                .read(backupControllerProvider.notifier)
                                .pickAndInspectBackup();
                            if (ready && context.mounted) {
                              context.push(AppRoutes.restorePreview);
                            }
                          },
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Import & Restore JSON (Replace All)'),
                  ),
                  if (backupState is BackupBusy) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Text(backupState.label),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.offline_bolt_outlined),
              title: Text('100% Offline-First Storage'),
              subtitle: Text(
                'All durations are stored in integer seconds inside local SQLite '
                'via Drift with foreign key enforcement.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
