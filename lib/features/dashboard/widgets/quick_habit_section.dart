import 'package:flutter/material.dart';
import '../../../app/theme/app_icons.dart';

class QuickHabitTileItem {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final String rateLabel;
  final VoidCallback onTap;

  const QuickHabitTileItem({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.rateLabel,
    required this.onTap,
  });
}

class QuickHabitSection extends StatelessWidget {
  final String title;
  final String emptyLabel;
  final List<QuickHabitTileItem> items;
  final VoidCallback onManageTap;

  const QuickHabitSection({
    super.key,
    required this.title,
    required this.emptyLabel,
    required this.items,
    required this.onManageTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: onManageTap,
              child: const Text('Manage'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (items.isEmpty)
          Card(
            child: ListTile(
              title: Text(emptyLabel),
              trailing: TextButton(
                onPressed: onManageTap,
                child: const Text('Add'),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.75,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final color = Color(item.colorValue);
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: color.withValues(alpha: 0.16),
                              child: Icon(
                                AppIcons.resolve(item.iconKey),
                                color: color,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          item.rateLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
