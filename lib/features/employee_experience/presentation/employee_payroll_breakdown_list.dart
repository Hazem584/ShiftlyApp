import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_helpers.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

class EmployeePayrollBreakdownList extends StatelessWidget {
  const EmployeePayrollBreakdownList({
    super.key,
    required this.kind,
    required this.summary,
    required this.records,
    required this.hidden,
    required this.tint,
  });

  final PayrollBreakdownKind kind;
  final EmployeeDashboardSummary summary;
  final List<AttendanceRecordApi> records;
  final bool hidden;
  final Color tint;

  @override
  Widget build(BuildContext context) => ListView.separated(
    shrinkWrap: true,
    itemCount: records.length,
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (_, i) {
      final r = records[i];
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(breakdownDate(r)),
        subtitle: Text(
          r.templateName ?? r.shift?.notes ?? r.dayDecisionReason ?? '',
        ),
        trailing: Text(
          breakdownValue(
            context,
            kind: kind,
            record: r,
            s: summary,
            hidden: hidden,
          ),
          style: TextStyle(color: tint, fontWeight: FontWeight.w700),
        ),
      );
    },
  );
}
