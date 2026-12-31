import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_day_strip.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_week_header.dart';

class EmployeeScheduleHeaderSection extends StatelessWidget {
  const EmployeeScheduleHeaderSection({
    super.key,
    required this.firstDay,
    required this.lastDay,
    required this.month,
    required this.timezone,
    required this.busy,
    required this.activeDays,
    this.selected,
    this.onSelect,
    required this.onMove,
    this.onToday,
  });

  final int firstDay, lastDay;
  final DateTime month;
  final String timezone;
  final bool busy;
  final Set<int> activeDays;
  final int? selected;
  final ValueChanged<int?>? onSelect;
  final Future<void> Function(int) onMove;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      EmployeeScheduleWeekHeader(
        firstDay: firstDay,
        lastDay: lastDay,
        month: month,
        timezone: timezone,
        busy: busy,
        onMove: onMove,
        onToday: onToday,
      ),
      const SizedBox(height: 12),
      MotionEntry(
        key: ValueKey((month, firstDay)),
        child: EmployeeScheduleDayStrip(
          firstDay: firstDay,
          lastDay: lastDay,
          month: month,
          timezone: timezone,
          activeDays: activeDays,
          selected: selected,
          onSelect: busy ? null : onSelect,
        ),
      ),
    ],
  );
}
