import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_icons.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../core/widgets/transaction_snackbar.dart';
import '../../../domain/models/active_timer.dart';
import '../../../domain/models/ledger_transaction.dart';
import '../../../state/database_providers.dart';
import '../../../state/timer_providers.dart';

class ActiveTimerBanner extends ConsumerWidget {
  final ActiveTimer timer;

  const ActiveTimerBanner({super.key, required this.timer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final elapsedSeconds =
        ref.watch(liveTimerElapsedSecondsProvider).valueOrNull ??
            timer.elapsedSecondsAt(DateTime.now().toUtc());
    final engine = ref.read(rewardBalanceEngineProvider);
    final delta = engine.calculatePreviewDelta(
      type: timer.type,
      loggedSeconds: elapsedSeconds,
      ratio: timer.ratio,
    );
    final isBusy = ref.watch(activeTimerControllerProvider).isLoading;

    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(timer.colorValue).withValues(alpha: 0.2),
                  child: Icon(
                    AppIcons.resolve(timer.iconKey),
                    color: Color(timer.colorValue),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${timer.type == TransactionType.earn ? 'Earning' : 'Spending'}: ${timer.habitNameSnapshot}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Projected: ${DurationFormatter.formatSigned(delta)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  DurationFormatter.formatClock(elapsedSeconds),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () => ref
                          .read(activeTimerControllerProvider.notifier)
                          .cancelTimer(),
                  child: const Text('Discard'),
                ),
                const SizedBox(width: 6),
                OutlinedButton.icon(
                  onPressed: isBusy
                      ? null
                      : () {
                          final notifier =
                              ref.read(activeTimerControllerProvider.notifier);
                          if (timer.isPaused) {
                            notifier.resumeTimer();
                          } else {
                            notifier.pauseTimer();
                          }
                        },
                  icon: Icon(
                    timer.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    size: 18,
                  ),
                  label: Text(timer.isPaused ? 'Resume' : 'Pause'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: (isBusy || elapsedSeconds <= 0)
                      ? null
                      : () async {
                          final tx = await ref
                              .read(activeTimerControllerProvider.notifier)
                              .finishAndLog();
                          if (tx != null && context.mounted) {
                            showLoggedTransactionSnackBar(context, ref, tx);
                          }
                        },
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Log'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
