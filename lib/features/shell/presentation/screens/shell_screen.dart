import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/routing/route_back_boundary.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/workspace_content_frame.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_appearance.dart';
import 'package:shiftly/features/shell/presentation/widgets/app_bottom_navigation.dart';
import 'package:shiftly/features/shell/presentation/widgets/shell_keyboard_shortcuts.dart';
import 'package:shiftly/features/shell/presentation/widgets/workspace_navigation_rail.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) =>
      ManagerAppearance(child: Builder(builder: _build));
  Widget _build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 840 && constraints.maxHeight >= 600;
      void select(int index) {
        hapticSelection();
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      }

      final uri = GoRouterState.of(context).uri;
      final fallback = switch (uri.path) {
        '/work' when uri.queryParameters.containsKey('tab') => '/work',
        '/employees' when uri.queryParameters.containsKey('tab') =>
          '/employees',
        '/dashboard' => null,
        _ => '/dashboard',
      };
      return RouteBackBoundary(
        fallback: fallback,
        child: ShellKeyboardShortcuts(
          onSelectBranch: select,
          child: Scaffold(
            body: Row(
              children: [
                if (wide) ...[
                  WorkspaceNavigationRail(
                    extended: constraints.maxWidth >= 1200,
                    selectedIndex: navigationShell.currentIndex,
                    onSelected: select,
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: WorkspaceContentFrame(
                    framed: wide,
                    child: navigationShell,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: wide
                ? null
                : AppBottomNavigation(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: select,
                  ),
          ),
        ),
      );
    },
  );
}
