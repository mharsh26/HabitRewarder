import 'package:flutter/material.dart';

/// Curated cross-platform icon registry keyed by stable string identifiers.
/// Using string keys instead of raw codePoints ensures Flutter icon tree-shaking
/// compatibility and identical visuals across Android and iOS.
abstract final class AppIcons {
  static const String defaultGoodKey = 'book';
  static const String defaultRewardKey = 'gamepad';

  static const Map<String, IconData> registry = {
    'book': Icons.menu_book_rounded,
    'fitness': Icons.fitness_center_rounded,
    'run': Icons.directions_run_rounded,
    'code': Icons.code_rounded,
    'study': Icons.school_rounded,
    'meditation': Icons.self_improvement_rounded,
    'work': Icons.work_outline_rounded,
    'clean': Icons.cleaning_services_rounded,
    'music': Icons.music_note_rounded,
    'water': Icons.water_drop_rounded,
    'gamepad': Icons.sports_esports_rounded,
    'tv': Icons.tv_rounded,
    'movie': Icons.movie_rounded,
    'phone': Icons.smartphone_rounded,
    'coffee': Icons.coffee_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'pizza': Icons.local_pizza_rounded,
    'star': Icons.star_rounded,
  };

  static const List<String> goodHabitKeys = [
    'book',
    'fitness',
    'run',
    'code',
    'study',
    'meditation',
    'work',
    'clean',
    'music',
    'water',
  ];

  static const List<String> rewardHabitKeys = [
    'gamepad',
    'tv',
    'movie',
    'phone',
    'coffee',
    'shopping',
    'pizza',
    'music',
    'star',
  ];

  static IconData resolve(String? key) {
    if (key == null) return Icons.star_rounded;
    return registry[key] ?? Icons.star_rounded;
  }
}

/// Curated cross-platform ARGB color palette for habits.
abstract final class AppHabitColors {
  static const int defaultGoodColor = 0xFF2E7D32;
  static const int defaultRewardColor = 0xFFD81B60;

  static const List<int> palette = [
    0xFF2E7D32, // Emerald Green
    0xFF00897B, // Teal
    0xFF1565C0, // Cobalt Blue
    0xFF3949AB, // Indigo
    0xFF6A1B9A, // Deep Purple
    0xFFD81B60, // Rose
    0xFFC62828, // Crimson
    0xFFEF6C00, // Deep Orange
    0xFFF9A825, // Amber
    0xFF455A64, // Blue Grey
  ];
}
