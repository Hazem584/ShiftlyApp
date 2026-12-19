import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';

class ManagerActionLinks extends StatelessWidget {
  const ManagerActionLinks({super.key});

  static const _links = [
    ('Team records', 'Attendance logs', 'attendance', Icons.fact_check_outlined),
    ('Team requests', 'Leave & off days', 'leave', Icons.event_available_outlined),
    ('Review requests', 'Correction requests', 'corrections', Icons.rule_outlined),
    ('Monthly calendar', 'Monthly overview', 'calendar', Icons.calendar_month_outlined),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;
      const gap = 12.0;
      final twoCols = constraints.maxWidth >= 300;
      final width = twoCols ? (constraints.maxWidth - gap) / 2 : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, sub, tab, icon) in _links)
            SizedBox(
              width: width,
              child: Material(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: ValueKey('manager-action-$tab'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push(
                    tab == 'attendance' ? AppRoutes.teamRecords : '/work?tab=$tab',
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, size: 22, color: colors.primary),
                            ),
                            Icon(Icons.chevron_right_rounded, size: 20, color: colors.onSurfaceVariant),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          context.tr(label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          context.tr(sub),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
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
