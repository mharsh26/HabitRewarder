import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/dashboard_page.dart';
import '../../features/habits/good_habit_form_page.dart';
import '../../features/habits/habits_page.dart';
import '../../features/habits/reward_habit_form_page.dart';
import '../../features/ledger/ledger_page.dart';
import '../../features/settings/restore_preview_page.dart';
import '../../features/settings/settings_page.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (_, __) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                builder: (_, __) => const HabitsPage(),
                routes: [
                  GoRoute(
                    path: 'good/new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, __) => const GoodHabitFormPage(),
                  ),
                  GoRoute(
                    path: 'good/:id/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, state) => GoodHabitFormPage(
                      habitId: state.pathParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: 'reward/new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, __) => const RewardHabitFormPage(),
                  ),
                  GoRoute(
                    path: 'reward/:id/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, state) => RewardHabitFormPage(
                      habitId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ledger,
                builder: (_, __) => const LedgerPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, __) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: 'restore-preview',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, __) => const RestorePreviewPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _AppShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _AppShellScaffold({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Ledger',
          ),
          NavigationDestination(
            icon: Icon(Icons.backup_outlined),
            selectedIcon: Icon(Icons.backup_rounded),
            label: 'Backup',
          ),
        ],
      ),
    );
  }
}
