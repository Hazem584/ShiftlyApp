import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';

List<Widget> buildManagerAttendanceBars(
  BuildContext context,
  ManagerDashboardSummary s,
) {
  final sched = s.scheduledToday;
  final attended = s.clockedInNow + s.completedToday;
  final onTime = (attended - s.lateToday).clamp(0, sched);
  double? rate(int count) => sched > 0 ? (count / sched).clamp(0.0, 1.0) : null;
  final onTimePct = rate(onTime);
  final latePct = rate(s.lateToday);
  final absentPct = rate(s.missedToday);
  return [
    const SizedBox(height: 16),
    _bar(context, 'On-time rate', onTimePct, const Color(0xFF6EE7B7)),
    const SizedBox(height: 6),
    _bar(context, 'Late rate', latePct, const Color(0xFFFFCC83)),
    const SizedBox(height: 6),
    _bar(context, 'Absence rate', absentPct, const Color(0xFFFF9E9E)),
  ];
}

Widget _bar(BuildContext ctx, String label, double? ratio, Color color) {
  final percentage = ratio == null
      ? '—'
      : '${(ratio * 100).toStringAsFixed(0)}%';
  return Semantics(
    label: ctx.tr(label),
    value: percentage,
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      duration: motionDuration(ctx, 340),
      tween: Tween(begin: 0, end: ratio ?? 0),
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ctx.tr(label),
                  style: const TextStyle(
                    color: EmployeeDesign.heroText,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ratio == null ? '—' : '${(value * 100).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio == null ? 0 : value,
              minHeight: 6,
              color: color,
              backgroundColor: const Color(0xFF414966),
            ),
          ),
        ],
      ),
    ),
  );
}
