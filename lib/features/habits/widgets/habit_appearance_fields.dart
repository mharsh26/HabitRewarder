import 'package:flutter/material.dart';
import '../../../app/theme/app_icons.dart';

/// Shared appearance inputs (name, iconKey, colorValue) used by both
/// Good Habit and Reward Habit creation/editing forms.
class HabitAppearanceFields extends StatelessWidget {
  final TextEditingController nameController;
  final String nameLabel;
  final String nameHint;
  final List<String> availableIconKeys;
  final String selectedIconKey;
  final ValueChanged<String> onIconSelected;
  final int selectedColorValue;
  final ValueChanged<int> onColorSelected;

  const HabitAppearanceFields({
    super.key,
    required this.nameController,
    required this.nameLabel,
    required this.nameHint,
    required this.availableIconKeys,
    required this.selectedIconKey,
    required this.onIconSelected,
    required this.selectedColorValue,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: nameController,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: nameLabel,
            hintText: nameHint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a name.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Text('Icon', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableIconKeys.map((key) {
            final selected = key == selectedIconKey;
            return ChoiceChip(
              label: Icon(
                AppIcons.resolve(key),
                color: selected ? Color(selectedColorValue) : null,
              ),
              selected: selected,
              onSelected: (_) => onIconSelected(key),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('Color', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppHabitColors.palette.map((colorVal) {
            final selected = colorVal == selectedColorValue;
            return GestureDetector(
              onTap: () => onColorSelected(colorVal),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(colorVal),
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(
                          color: theme.colorScheme.onSurface,
                          width: 3,
                        )
                      : null,
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
