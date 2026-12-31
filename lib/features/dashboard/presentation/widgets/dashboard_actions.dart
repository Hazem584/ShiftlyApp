import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';

const _employeeActions = [
  (
    'employee-assigned-tasks',
    Icons.assignment_outlined,
    'Assigned to you',
    '/assigned-tasks',
  ),
  (
    'employee-history-link',
    Icons.history_rounded,
    'Attendance history',
    '/employee?tab=history',
  ),
];
const _managerActions = [
  (
    'dashboard-records',
    Icons.fact_check_outlined,
    'Team records',
    AppRoutes.teamRecords,
  ),
  (
    'dashboard-calendar',
    Icons.calendar_month_outlined,
    'Monthly calendar',
    '/work?tab=calendar',
  ),
];

class DashboardActions extends StatelessWidget {
  const DashboardActions.employee({super.key}) : _employee = true;
  const DashboardActions.manager({super.key}) : _employee = false;

  final bool _employee;

  @override
  Widget build(BuildContext context) {
    final actions = _employee ? _employeeActions : _managerActions;
    final colors = Theme.of(context).colorScheme;
    final buttons = [
      for (final (id, icon, label, path) in actions)
        AnimatedPressScale(
          child: FilledButton.tonal(
            key: Key(id),
            style: FilledButton.styleFrom(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {
              hapticSelection();
              context.push(path);
            },
            child: Row(
              children: [
                Icon(icon, size: 21),
                const SizedBox(width: 8),
                Expanded(child: Text(context.tr(label))),
              ],
            ),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            constraints.maxWidth < 310 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        if (stack) {
          return Column(
            children: [buttons.first, const SizedBox(height: 10), buttons.last],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: buttons.first),
              const SizedBox(width: 12),
              Expanded(child: buttons.last),
            ],
          ),
        );
      },
    );
  }
}
