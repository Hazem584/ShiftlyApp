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
    onStatusChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    key: const Key('employee-status-filter'),
    spacing: 8,
    runSpacing: 8,
    children: [
      ChoiceChip(
        label: Text(context.tr('All')),
        selected: status == null && attendanceFilter == null,
        onSelected: (_) => _pickAttendance(null),
      ),
      ChoiceChip(
        label: Text(context.tr('On shift')),
        selected: attendanceFilter == EmployeeAttendanceFilter.onShift,
        onSelected: (_) => _pickAttendance(EmployeeAttendanceFilter.onShift),
      ),
      ChoiceChip(
        label: Text(context.tr('Late')),
        selected: attendanceFilter == EmployeeAttendanceFilter.late,
        onSelected: (_) => _pickAttendance(EmployeeAttendanceFilter.late),
      ),
      ChoiceChip(
        label: Text(context.tr('Absent')),
        selected: attendanceFilter == EmployeeAttendanceFilter.absent,
        onSelected: (_) => _pickAttendance(EmployeeAttendanceFilter.absent),
      ),
      ChoiceChip(
        label: Text(context.tr('Inactive')),
        selected: status == EmployeeStatusFilter.suspended,
        onSelected: (_) {
          hapticSelection();
          onAttendanceChanged?.call(null);
          onStatusChanged?.call(EmployeeStatusFilter.suspended);
        },
      ),
    ],
  );
}
