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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      const gap = 10.0;
      final twoColumns =
          constraints.maxWidth >= 310 &&
          MediaQuery.textScalerOf(context).scale(14) <= 21;
      final width = twoColumns
          ? (constraints.maxWidth - gap) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, tab, icon) in _links)
            SizedBox(
              width: width,
              child: ActionChip(
                key: ValueKey('manager-action-$tab'),
                backgroundColor: colors.surface,
                side: BorderSide(color: colors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                onPressed: () => context.push(
                  tab == 'attendance'
                      ? AppRoutes.teamRecords
                      : '/work?tab=$tab',
                ),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 28),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr(label),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
