import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

class EmployeeStatusFilterChips extends StatelessWidget {
  const EmployeeStatusFilterChips({
    this.attendanceFilter,
    this.status,
    this.onAttendanceChanged,
    this.onStatusChanged,
    super.key,
  });

  final EmployeeAttendanceFilter? attendanceFilter;
  final EmployeeStatusFilter? status;
  final ValueChanged<EmployeeAttendanceFilter?>? onAttendanceChanged;
  final ValueChanged<EmployeeStatusFilter?>? onStatusChanged;

  void _pickAttendance(EmployeeAttendanceFilter? filter) {
    hapticSelection();
    onAttendanceChanged?.call(filter);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Wrap(
      key: const Key('employee-status-filter'),
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(context.tr('All')),
          selected: status == null && attendanceFilter == null,
          onSelected: (_) => onStatusChanged?.call(null),
        ),
        ChoiceChip(
          label: Text(context.tr('On shift')),
          selected: attendanceFilter == EmployeeAttendanceFilter.onShift,
          onSelected: (v) =>
              _pickAttendance(v ? EmployeeAttendanceFilter.onShift : null),
        ),
        ChoiceChip(
          label: Text(context.tr('Active')),
          selected: status == EmployeeStatusFilter.active,
          onSelected: (v) =>
              onStatusChanged?.call(v ? EmployeeStatusFilter.active : null),
        ),
        ChoiceChip(
          label: Text(context.tr('Late')),
          selected: attendanceFilter == EmployeeAttendanceFilter.late,
          onSelected: (v) =>
              _pickAttendance(v ? EmployeeAttendanceFilter.late : null),
        ),
        ChoiceChip(
          label: Text(context.tr('Absent')),
          selected: attendanceFilter == EmployeeAttendanceFilter.absent,
          onSelected: (v) =>
              _pickAttendance(v ? EmployeeAttendanceFilter.absent : null),
        ),
        ChoiceChip(
          label: Text(context.tr('Inactive')),
          selected: status == EmployeeStatusFilter.suspended,
          onSelected: (_) {
            hapticSelection();
            onStatusChanged?.call(EmployeeStatusFilter.suspended);
          },
        ),
      ],
    ),
  );
}
