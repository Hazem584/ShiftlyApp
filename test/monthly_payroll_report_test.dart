import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

void main() {
  test(
    'manager monthly report and export use the employee payroll summary',
    () {
      final report = AttendanceReport(
        workspaceId: 'workspace',
        workspaceName: 'Company',
        timezone: 'Africa/Cairo',
        range: ReportRange(DateTime.utc(2026, 12), DateTime.utc(2026, 12, 31)),
        generatedAt: DateTime.utc(2026, 12, 18),
        employees: const [ReportEmployee('employee', 'Employee')],
        records: const [],
        monthlyPayroll: const {
          'employee': EmployeeDashboardSummary(
            pendingLeaveRequests: 0,
            approvedLeaveRequests: 0,
            unreadNotifications: 0,
            basePayMonth: 8000,
            overtimePayMonth: 100,
            netPayMonth: 8100,
            lateCountMonth: 5,
          ),
        },
      );
      final row = report.rowsFor('employee').single;
      expect(row.netPay, 8100);
      final slip = row.toPayslipInput(
        workspaceName: 'Company',
        periodLabel: 'Dec',
      );
      expect(slip.netPay, 8100);
      expect(slip.overtimePay, 100);
      expect(slip.lateCount, 5);
    },
  );
}
