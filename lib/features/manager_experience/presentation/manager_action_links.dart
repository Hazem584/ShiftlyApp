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
      final twoCols = constraints.maxWidth >= 300;
      final width = twoCols ? (constraints.maxWidth - gap) / 2 : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, tab, icon) in _links)
            SizedBox(
              width: width,
              child: Material(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  key: ValueKey('manager-action-$tab'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => context.push(
                    tab == 'attendance' ? AppRoutes.teamRecords : '/work?tab=$tab',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon, size: 18, color: colors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr(label),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
