import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_icons.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../domain/models/reward_habit.dart';
import '../../../state/habit_providers.dart';
import 'widgets/habit_appearance_fields.dart';

class RewardHabitFormPage extends ConsumerStatefulWidget {
  final String? habitId;

  const RewardHabitFormPage({super.key, this.habitId});

  @override
  ConsumerState<RewardHabitFormPage> createState() =>
      _RewardHabitFormPageState();
}

class _RewardHabitFormPageState extends ConsumerState<RewardHabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _multiplierController = TextEditingController(text: '1.0');

  String _iconKey = AppIcons.defaultRewardKey;
  int _colorValue = AppHabitColors.defaultRewardColor;
  bool _initializedFromExisting = false;
  RewardHabit? _existing;

  @override
  void dispose() {
    _nameController.dispose();
    _multiplierController.dispose();
    super.dispose();
  }

  void _populateIfReady(RewardHabit? habit) {
    if (_initializedFromExisting || habit == null) return;
    _initializedFromExisting = true;
    _existing = habit;
    _nameController.text = habit.name;
    _multiplierController.text = habit.costMultiplier.toString();
    _iconKey = habit.iconKey;
    _colorValue = habit.colorValue;
  }

  double get _effectiveMultiplier {
    final text = _multiplierController.text.trim();
    if (text.isEmpty) return 1.0;
    return double.tryParse(text) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habitId != null;
    if (isEditing) {
      final existingAsync = ref.watch(rewardHabitByIdProvider(widget.habitId!));
      if (existingAsync.isLoading && !_initializedFromExisting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      _populateIfReady(existingAsync.valueOrNull);
    }

    final actionState = ref.watch(habitActionsControllerProvider);
    final mult = _effectiveMultiplier;
    final previewCost = mult > 0 ? (1800 * mult).round() : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Reward Habit' : 'New Reward Habit'),
        actions: [
          if (_existing != null)
            TextButton.icon(
              onPressed: actionState.isLoading
                  ? null
                  : () async {
                      await ref
                          .read(habitActionsControllerProvider.notifier)
                          .setRewardHabitArchived(
                            _existing!.id,
                            archived: !_existing!.isArchived,
                          );
                      if (context.mounted) context.pop();
                    },
              icon: Icon(
                _existing!.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
              label: Text(_existing!.isArchived ? 'Restore' : 'Archive'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            HabitAppearanceFields(
              nameController: _nameController,
              nameLabel: 'Reward Habit Name',
              nameHint: 'e.g. Gaming, YouTube, Social Media',
              availableIconKeys: AppIcons.rewardHabitKeys,
              selectedIconKey: _iconKey,
              onIconSelected: (k) => setState(() => _iconKey = k),
              selectedColorValue: _colorValue,
              onColorSelected: (c) => setState(() => _colorValue = c),
            ),
            const SizedBox(height: 20),
            Text(
              'Optional Cost Multiplier (defaults to 1.0 = 1:1 minute)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in const [0.5, 1.0, 1.5, 2.0])
                  ActionChip(
                    label: Text('${m}x'),
                    onPressed: () => setState(() {
                      _multiplierController.text = m.toString();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _multiplierController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Cost Multiplier',
                hintText: '1.0',
              ),
              onChanged: (_) => setState(() {}),
              validator: (val) {
                final text = (val ?? '').trim();
                if (text.isEmpty) return null; // Defaults to 1.0
                final parsed = double.tryParse(text);
                if (parsed == null || !parsed.isFinite || parsed <= 0) {
                  return 'Enter a number > 0 (or leave blank for 1.0)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: const Text('30 mins of this reward costs:'),
                trailing: Text(
                  previewCost > 0
                      ? '-${DurationFormatter.formatUnsigned(previewCost)}'
                      : '--',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: actionState.isLoading ? null : _submit,
              child: Text(isEditing ? 'Save Changes' : 'Create Reward Habit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final text = _multiplierController.text.trim();
    final multiplier = text.isEmpty ? 1.0 : double.parse(text);

    final saved = await ref
        .read(habitActionsControllerProvider.notifier)
        .saveRewardHabit(
          existingId: widget.habitId,
          name: _nameController.text,
          iconKey: _iconKey,
          colorValue: _colorValue,
          costMultiplier: multiplier,
        );
    if (saved != null && mounted) {
      context.pop();
    }
  }
}
