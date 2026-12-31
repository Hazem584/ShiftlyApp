import 'package:flutter/material.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_action_link_tile.dart';

class ManagerActionLinks extends StatelessWidget {
  const ManagerActionLinks({
    super.key,
    this.leaveCount = 0,
    this.correctionCount = 0,
  });

  final int leaveCount;
  final int correctionCount;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      const gap = 12.0;
      final large = MediaQuery.textScalerOf(context).scale(14) > 18;
      final twoCols = constraints.maxWidth >= (large ? 500 : 300);
      final width = constraints.maxWidth >= 900 && !large
          ? (constraints.maxWidth - 3 * gap) / 4
          : twoCols
          ? (constraints.maxWidth - gap) / 2
          : constraints.maxWidth;
      final links = [
        (
          'Team records',
          'Attendance logs',
          'attendance',
          Icons.fact_check_outlined,
          colors.primary,
          0,
        ),
        (
          'Team requests',
          'Leave & off days',
          'leave',
          Icons.event_available_outlined,
          const Color(0xFFF59E0B),
          leaveCount,
        ),
        (
          'Review requests',
          'Correction requests',
          'corrections',
          Icons.rule_outlined,
          const Color(0xFF818CF8),
          correctionCount,
        ),
        (
          'Monthly calendar',
          'Monthly overview',
          'calendar',
          Icons.calendar_month_outlined,
          const Color(0xFF34D399),
          0,
        ),
      ];
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, sub, tab, icon, accent, count) in links)
            ManagerActionLinkTile(
              label: label,
              subtitle: sub,
              tab: tab,
              icon: icon,
              accent: accent,
              width: width,
              count: count,
            ),
        ],
      );
    },
  );
}
