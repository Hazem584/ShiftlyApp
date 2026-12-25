import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/app_routes.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_action_link_header.dart';

class ManagerActionLinkTile extends StatelessWidget {
  const ManagerActionLinkTile({
    super.key,
    required this.label,
    required this.subtitle,
    required this.tab,
    required this.icon,
    required this.accent,
    required this.width,
    this.count = 0,
  });

  final String label, subtitle, tab;
  final IconData icon;
  final Color accent;
  final double width;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final route = tab == 'attendance'
        ? AppRoutes.teamRecords
        : '/work?tab=$tab';
    final semLabel = [
      context.tr(label),
      context.tr(subtitle),
      if (count > 0) context.tr('{count} pending', {'count': '$count'}),
    ].join(', ');
    return SizedBox(
      width: width,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          label: semLabel,
          child: Material(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: ValueKey('manager-action-$tab'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push(route),
              child: Container(
                padding: const EdgeInsets.all(14),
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
                    ManagerActionLinkHeader(
                      icon: icon,
                      accent: accent,
                      count: count,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(subtitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
