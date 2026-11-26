abstract final class AppRoutes {
  static const String dashboard = '/';
  static const String habits = '/habits';
  static const String newGoodHabit = '/habits/good/new';
  static String editGoodHabit(String id) => '/habits/good/$id/edit';
  static const String newRewardHabit = '/habits/reward/new';
  static String editRewardHabit(String id) => '/habits/reward/$id/edit';
  static const String ledger = '/ledger';
  static const String settings = '/settings';
  static const String restorePreview = '/settings/restore-preview';
}
