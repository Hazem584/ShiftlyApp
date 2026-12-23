import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_decision_dialog_helpers.dart';

List<Widget> daySelectors(
  BuildContext context,
  List<Employee> employees,
  String? employeeId,
  String status,
  bool saving,
  ValueChanged<String?> selectEmployee,
  ValueChanged<String?> selectStatus,
) => [
  DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: employeeId,
    decoration: InputDecoration(labelText: context.tr('Employee')),
    items: employees
        .map(
          (e) => DropdownMenuItem(
            value: e.id,
            child: Text(e.displayName, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: saving ? null : selectEmployee,
  ),
  const SizedBox(height: 12),
  DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: status,
    decoration: InputDecoration(labelText: context.tr('Attendance status')),
    items: const ['PRESENT', 'LATE', 'ABSENT', 'WEEK_OFF', 'LEAVE', 'AUTO']
        .map(
          (s) => DropdownMenuItem(
            value: s,
            child: Text(context.tr(attendanceDecisionLabel(s))),
          ),
        )
        .toList(),
    onChanged: saving ? null : selectStatus,
  ),
];
