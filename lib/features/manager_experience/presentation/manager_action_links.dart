import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';

class ManagerActionLinks extends StatelessWidget {
  const ManagerActionLinks({super.key});

  static const _links = [
    ('Team records', 'attendance', Icons.fact_check_outlined),
    ('Team requests', 'leave', Icons.event_available_outlined),
    ('Review requests', 'corrections', Icons.rule_outlined),
    ('Monthly calendar', 'calendar', Icons.calendar_month_outlined),
  ];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (label, tab, icon) in _links)
        ActionChip(
          key: ValueKey('manager-action-$tab'),
          avatar: Icon(icon, size: 18),
          label: Text(context.tr(label)),
          onPressed: () => context.push(
            tab == 'attendance' ? AppRoutes.teamRecords : '/work?tab=$tab',
          ),
        ),
    ],
  );
}
