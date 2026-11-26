import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_icons.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../domain/models/good_habit.dart';
import '../../../state/habit_providers.dart';
import 'widgets/habit_appearance_fields.dart';

class GoodHabitFormPage extends ConsumerStatefulWidget {
  final String? habitId;

  const GoodHabitFormPage({super.key, this.habitId});

  @override
  ConsumerState<GoodHabitFormPage> createState() => _GoodHabitFormPageState();
}

class _GoodHabitFormPageState extends ConsumerState<GoodHabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _denominatorController = TextEditingController(text: '60');
  final _numeratorController = TextEditingController(text: '20');

  String _iconKey = AppIcons.defaultGoodKey;
  int _colorValue = AppHabitColors.defaultGoodColor;
  bool _initializedFromExisting = false;
  GoodHabit? _existing;

  @override
  void dispose() {
    _nameController.dispose();
    _denominatorController.dispose();
    _numeratorController.dispose();
    super.dispose();
  }

  void _populateIfReady(GoodHabit? habit) {
    if (_initializedFromExisting || habit == null) return;
    _initializedFromExisting = true;
    _existing = habit;
    _nameController.text = habit.name;
    _denominatorController.text = habit.ratioDenominator.toString();
    _numeratorController.text = habit.ratioNumerator.toString();
    _iconKey = habit.iconKey;
    _colorValue = habit.colorValue;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habitId != null;
    if (isEditing) {
      final existingAsync = ref.watch(goodHabitByIdProvider(widget.habitId!));
      if (existingAsync.isLoading && !_initializedFromExisting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      _populateIfReady(existingAsync.valueOrNull);
    }

    final actionState = ref.watch(habitActionsControllerProvider);
    final den = int.tryParse(_denominatorController.text.trim()) ?? 0;
    final num = int.tryParse(_numeratorController.text.trim()) ?? 0;
    final previewEarned =
        (den > 0 && num > 0) ? ((3600 * (num / den)).round()) : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Good Habit' : 'New Good Habit'),
        actions: [
          if (_existing != null)
            TextButton.icon(
              onPressed: actionState.isLoading
                  ? null
                  : () async {
                      await ref
                          .read(habitActionsControllerProvider.notifier)
                          .setGoodHabitArchived(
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
              nameLabel: 'Good Habit Name',
              nameHint: 'e.g. Deep Work, Reading, Workout',
              availableIconKeys: AppIcons.goodHabitKeys,
              selectedIconKey: _iconKey,
              onIconSelected: (k) => setState(() => _iconKey = k),
              selectedColorValue: _colorValue,
              onColorSelected: (c) => setState(() => _colorValue = c),
            ),
            const SizedBox(height: 20),
            Text(
              'Conversion Ratio',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in const [(60, 20), (60, 30), (30, 15), (1, 1)])
                  ActionChip(
                    label: Text('${preset.$1}m -> ${preset.$2}m'),
                    onPressed: () => setState(() {
                      _denominatorController.text = preset.$1.toString();
                      _numeratorController.text = preset.$2.toString();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _denominatorController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Habit mins',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: _positiveIntValidator,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.arrow_forward_rounded),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _numeratorController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Reward mins',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: _positiveIntValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: const Text('1 hour of this habit earns:'),
                trailing: Text(
                  previewEarned > 0
                      ? '+${DurationFormatter.formatUnsigned(previewEarned)}'
                      : '--',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: actionState.isLoading ? null : _submit,
              child: Text(isEditing ? 'Save Changes' : 'Create Good Habit'),
            ),
          ],
        ),
      ),
    );
  }

  String? _positiveIntValidator(String? val) {
    final parsed = int.tryParse((val ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Must be > 0';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final saved = await ref
        .read(habitActionsControllerProvider.notifier)
        .saveGoodHabit(
          existingId: widget.habitId,
          name: _nameController.text,
          iconKey: _iconKey,
          colorValue: _colorValue,
          ratioNumerator: int.parse(_numeratorController.text.trim()),
          ratioDenominator: int.parse(_denominatorController.text.trim()),
        );
    if (saved != null && mounted) {
      context.pop();
    }
  }
}
