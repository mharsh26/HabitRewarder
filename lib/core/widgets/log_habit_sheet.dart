import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_icons.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/good_habit.dart';
import '../../domain/models/ledger_transaction.dart';
import '../../domain/models/reward_habit.dart';
import '../../state/balance_providers.dart';
import '../../state/database_providers.dart';
import '../../state/ledger_providers.dart';
import '../../state/timer_providers.dart';
import '../utils/duration_formatter.dart';
import 'transaction_snackbar.dart';

class LogHabitTarget {
  final TransactionType type;
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int? ratioNumerator;
  final int? ratioDenominator;
  final double effectiveRatio;

  const LogHabitTarget._({
    required this.type,
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.ratioNumerator,
    required this.ratioDenominator,
    required this.effectiveRatio,
  });

  factory LogHabitTarget.good(GoodHabit habit) {
    return LogHabitTarget._(
      type: TransactionType.earn,
      id: habit.id,
      name: habit.name,
      iconKey: habit.iconKey,
      colorValue: habit.colorValue,
      ratioNumerator: habit.ratioNumerator,
      ratioDenominator: habit.ratioDenominator,
      effectiveRatio: habit.conversionRatio,
    );
  }

  factory LogHabitTarget.reward(RewardHabit habit) {
    return LogHabitTarget._(
      type: TransactionType.spend,
      id: habit.id,
      name: habit.name,
      iconKey: habit.iconKey,
      colorValue: habit.colorValue,
      ratioNumerator: null,
      ratioDenominator: null,
      effectiveRatio: habit.costMultiplier,
    );
  }
}

Future<void> showLogHabitSheet(
  BuildContext context, {
  required LogHabitTarget target,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => LogHabitSheet(target: target),
  );
}

class LogHabitSheet extends ConsumerStatefulWidget {
  final LogHabitTarget target;

  const LogHabitSheet({super.key, required this.target});

  @override
  ConsumerState<LogHabitSheet> createState() => _LogHabitSheetState();
}

class _LogHabitSheetState extends ConsumerState<LogHabitSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _hoursController = TextEditingController(text: '0');
  final _minutesController = TextEditingController(text: '30');
  final _secondsController = TextEditingController(text: '0');
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final activeTimer = ref.read(activeTimerProvider).valueOrNull;
    final isThisHabitRunning = activeTimer != null &&
        activeTimer.habitId == widget.target.id &&
        activeTimer.type == widget.target.type;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: isThisHabitRunning ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _manualTotalSeconds {
    final h = int.tryParse(_hoursController.text.trim()) ?? 0;
    final m = int.tryParse(_minutesController.text.trim()) ?? 0;
    final s = int.tryParse(_secondsController.text.trim()) ?? 0;
    return (h * 3600) + (m * 60) + s;
  }

  void _setManualDurationSeconds(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    setState(() {
      _hoursController.text = (clamped ~/ 3600).toString();
      _minutesController.text = ((clamped % 3600) ~/ 60).toString();
      _secondsController.text = (clamped % 60).toString();
    });
  }

  void _addManualMinutes(int minutes) {
    _setManualDurationSeconds(_manualTotalSeconds + (minutes * 60));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = widget.target;
    final currentBalance =
        ref.watch(rewardBalanceSecondsProvider).valueOrNull ?? 0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(target.colorValue).withValues(alpha: 0.16),
                  child: Icon(
                    AppIcons.resolve(target.iconKey),
                    color: Color(target.colorValue),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(target.name, style: theme.textTheme.titleLarge),
                      Text(
                        target.type == TransactionType.earn
                            ? '${target.ratioDenominator}m habit = ${target.ratioNumerator}m reward'
                            : 'Cost multiplier: ${target.effectiveRatio.toStringAsFixed(2)}x',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.timer_outlined), text: 'Live Timer'),
              Tab(icon: Icon(Icons.edit_calendar_outlined), text: 'Manual Duration'),
            ],
          ),
          SizedBox(
            height: 390,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLiveTimerTab(context, currentBalance),
                _buildManualTab(context, currentBalance),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveTimerTab(BuildContext context, int currentBalance) {
    final theme = Theme.of(context);
    final target = widget.target;
    final activeTimer = ref.watch(activeTimerProvider).valueOrNull;
    final elapsedSeconds =
        ref.watch(liveTimerElapsedSecondsProvider).valueOrNull ?? 0;
    final timerControllerState = ref.watch(activeTimerControllerProvider);
    final isBusy = timerControllerState.isLoading;

    final isThisHabitActive = activeTimer != null &&
        activeTimer.habitId == target.id &&
        activeTimer.type == target.type;
    final hasOtherActive = activeTimer != null && !isThisHabitActive;

    final engine = ref.read(rewardBalanceEngineProvider);
    final deltaSeconds = isThisHabitActive
        ? engine.calculatePreviewDelta(
            type: target.type,
            loggedSeconds: elapsedSeconds,
            ratio: target.effectiveRatio,
          )
        : 0;
    final projectedBalance = currentBalance + deltaSeconds;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasOtherActive) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Another timer is active (${activeTimer.habitNameSnapshot}). '
                'Starting this timer will replace it.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Center(
            child: Text(
              isThisHabitActive
                  ? DurationFormatter.formatClock(elapsedSeconds)
                  : '00:00',
              style: theme.textTheme.displayMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (isThisHabitActive)
            _ProjectedImpactBanner(
              deltaSeconds: deltaSeconds,
              projectedBalanceSeconds: projectedBalance,
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Optional note when logging',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 20),
          if (!isThisHabitActive)
            FilledButton.icon(
              onPressed: isBusy
                  ? null
                  : () async {
                      await ref
                          .read(activeTimerControllerProvider.notifier)
                          .startTimer(
                            type: target.type,
                            habitId: target.id,
                            replaceExisting: hasOtherActive,
                          );
                    },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                hasOtherActive
                    ? 'Replace & Start Live Timer'
                    : 'Start Live Timer',
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () {
                            final notifier = ref
                                .read(activeTimerControllerProvider.notifier);
                            if (activeTimer.isPaused) {
                              notifier.resumeTimer();
                            } else {
                              notifier.pauseTimer();
                            }
                          },
                    icon: Icon(
                      activeTimer.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                    ),
                    label: Text(activeTimer.isPaused ? 'Resume' : 'Pause'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: (isBusy || elapsedSeconds <= 0)
                        ? null
                        : () async {
                            final tx = await ref
                                .read(activeTimerControllerProvider.notifier)
                                .finishAndLog(note: _noteController.text);
                            if (tx != null && context.mounted) {
                              Navigator.of(context).pop();
                              showLoggedTransactionSnackBar(context, ref, tx);
                            }
                          },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Finish & Log'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: isBusy
                  ? null
                  : () => ref
                      .read(activeTimerControllerProvider.notifier)
                      .cancelTimer(),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Discard Timer'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildManualTab(BuildContext context, int currentBalance) {
    final target = widget.target;
    final loggedSeconds = _manualTotalSeconds;
    final engine = ref.read(rewardBalanceEngineProvider);
    final deltaSeconds = engine.calculatePreviewDelta(
      type: target.type,
      loggedSeconds: loggedSeconds,
      ratio: target.effectiveRatio,
    );
    final projectedBalance = currentBalance + deltaSeconds;
    final isLogging = ref.watch(loggingControllerProvider).isLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mins in [5, 15, 30, 60])
                ActionChip(
                  label: Text('+${mins}m'),
                  onPressed: () => _addManualMinutes(mins),
                ),
              ActionChip(
                label: const Text('Reset'),
                onPressed: () => _setManualDurationSeconds(0),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _durationField(_hoursController, 'Hours')),
              const SizedBox(width: 10),
              Expanded(child: _durationField(_minutesController, 'Minutes')),
              const SizedBox(width: 10),
              Expanded(child: _durationField(_secondsController, 'Seconds')),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Optional note',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 14),
          _ProjectedImpactBanner(
            deltaSeconds: deltaSeconds,
            projectedBalanceSeconds: projectedBalance,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (isLogging || loggedSeconds <= 0)
                ? null
                : () async {
                    final notifier =
                        ref.read(loggingControllerProvider.notifier);
                    final tx = target.type == TransactionType.earn
                        ? await notifier.logGoodHabit(
                            goodHabitId: target.id,
                            loggedSeconds: loggedSeconds,
                            note: _noteController.text,
                          )
                        : await notifier.logRewardHabit(
                            rewardHabitId: target.id,
                            loggedSeconds: loggedSeconds,
                            note: _noteController.text,
                          );
                    if (tx != null && context.mounted) {
                      Navigator.of(context).pop();
                      showLoggedTransactionSnackBar(context, ref, tx);
                    }
                  },
            icon: Icon(
              target.type == TransactionType.earn
                  ? Icons.add_circle_outline_rounded
                  : Icons.remove_circle_outline_rounded,
            ),
            label: Text(
              target.type == TransactionType.earn
                  ? 'Log Good Habit'
                  : 'Log Reward Habit',
            ),
          ),
        ],
      ),
    );
  }

  Widget _durationField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    );
  }
}

class _ProjectedImpactBanner extends StatelessWidget {
  final int deltaSeconds;
  final int projectedBalanceSeconds;

  const _ProjectedImpactBanner({
    required this.deltaSeconds,
    required this.projectedBalanceSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final isNegativeResult = projectedBalanceSeconds < 0;
    final fillColor = isNegativeResult
        ? AppTheme.negativeRedFill
        : AppTheme.positiveGreenFill;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reward Impact: ${DurationFormatter.formatSigned(deltaSeconds)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'New Balance: ${DurationFormatter.formatSigned(projectedBalanceSeconds)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (isNegativeResult) ...[
            const SizedBox(height: 6),
            const Text(
              'Warning: Balance will be negative. You can log this now, then earn Good Habits to bring it positive.',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
