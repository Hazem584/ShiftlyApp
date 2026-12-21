import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/routing/app_routes.dart';

import 'manager_action_link.dart';

class ManagerActionLinks extends StatelessWidget {
  const ManagerActionLinks({super.key});

  static const _links = [
    (
      'Team records',
      'Attendance logs',
      'attendance',
      Icons.fact_check_outlined,
    ),
    (
      'Team requests',
      'Leave & off days',
      'leave',
      Icons.event_available_outlined,
    ),
    (
      'Review requests',
      'Correction requests',
      'corrections',
      Icons.rule_outlined,
    ),
    (
      'Monthly calendar',
      'Monthly overview',
      'calendar',
      Icons.calendar_month_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final twoCols =
          constraints.maxWidth >= 320 &&
          MediaQuery.textScalerOf(context).scale(14) <= 19;
      final width = twoCols
          ? (constraints.maxWidth - gap) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, sub, tab, icon) in _links)
            SizedBox(
              width: width,
              child: managerActionLink(
                context,
                key: ValueKey('manager-action-$tab'),
                label: label,
                subtitle: sub,
                icon: icon,
                onTap: () => context.push(
                  tab == 'attendance'
                      ? AppRoutes.teamRecords
                      : '/work?tab=$tab',
                ),
              ),
            ),
        ],
      );
    },
  );
}
