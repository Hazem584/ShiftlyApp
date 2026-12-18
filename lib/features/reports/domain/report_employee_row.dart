import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/payroll/domain/payslip_input.dart';

import 'report_employee_payslip.dart';
import 'report_metrics.dart';

class ReportEmployeeRow {
  const ReportEmployeeRow(
    this.employee,
    this.metrics, {
    this.fullMonth = true,
    this.payrollDays,
    this.policy = const WorkspacePayrollPolicy(),
    this.ledger,
    this.monthly,
  });

  final EmployeeDashboardSummary? monthly;
  final ReportEmployee employee;
  final ReportMetrics metrics;
  final bool fullMonth;
  final ({int absent, int leave})? payrollDays;
  final WorkspacePayrollPolicy policy;
  final ({double advances, double bonuses, double penalties})? ledger;

  int get absentDays =>
      monthly?.absentDaysMonth ?? payrollDays?.absent ?? metrics.absentDays;
  double get hourlyRate => employee.hourlyRate ?? 0;

  double get effectiveHourlyRate {
    if (hourlyRate > 0) return hourlyRate;
    final salary = employee.monthlySalary ?? 0;
    final stdHours = policy.standardMonthlyHours <= 0
        ? 176
        : policy.standardMonthlyHours;
    return salary > 0 ? salary / stdHours : 0;
  }

  double get basePay {
    final summary = monthly;
    if (summary != null) return summary.basePayMonth;
    final salary = employee.monthlySalary;
    if (salary != null) {
      if (fullMonth) return salary;
      return (metrics.attendanceDays +
              (payrollDays?.leave ?? metrics.paidLeaveDays)) *
          employee.dailyRate;
    }
    final regularMinutes =
        metrics.workMinutes - metrics.extraMinutes - metrics.excessMinutes;
    return (regularMinutes < 0 ? 0 : regularMinutes) / 60 * hourlyRate;
  }

  double get absenceDeduction =>
      monthly?.absenceDeductionMonth ??
      (fullMonth ? absentDays * employee.dailyRate : 0);

  double get lateDeduction =>
      monthly?.lateDeductionMonth ??
      policy.calculateLateDeduction(
        monthlySalary: employee.monthlySalary,
        hourlyRate: hourlyRate,
        dailyRate: employee.dailyRate,
        lateCount: metrics.late,
        lateMinutes: metrics.lateMinutes,
      );

  double get advances => monthly?.advancesMonth ?? ledger?.advances ?? 0;
  double get bonuses => monthly?.bonusesMonth ?? ledger?.bonuses ?? 0;
  double get penalties => monthly?.penaltiesMonth ?? ledger?.penalties ?? 0;

  double get deductions =>
      absenceDeduction + lateDeduction + penalties + advances;

  double get overtimePay =>
      monthly?.overtimePayMonth ??
      (metrics.extraMinutes + metrics.excessMinutes) / 60 * effectiveHourlyRate;

  double get netPay =>
      monthly?.netPayMonth ??
      (basePay + overtimePay + bonuses - deductions).clamp(
        0.0,
        double.infinity,
      );

  PayslipInput toPayslipInput({
    required String workspaceName,
    required String periodLabel,
  }) => buildReportEmployeePayslip(
    this,
    workspaceName: workspaceName,
    periodLabel: periodLabel,
  );
}
