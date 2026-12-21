import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';

class DashboardActions extends StatelessWidget {
  const DashboardActions.employee({super.key}) : _employee = true;
  const DashboardActions.manager({super.key}) : _employee = false;

  final bool _employee;

  @override
  Widget build(BuildContext context) {
    final actions = _employee
        ? const [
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
          ]
        : const [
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
    final theme = Theme.of(context);
    final buttons = [
      for (final (id, icon, label, path) in actions)
        FilledButton.tonal(
          key: Key(id),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            minimumSize: const Size(0, 52),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => context.push(path),
          child: Row(
            children: [
              Icon(icon, size: 21),
              const SizedBox(width: 8),
              Expanded(child: Text(context.tr(label))),
            ],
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
