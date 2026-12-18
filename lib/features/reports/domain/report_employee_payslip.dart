import 'package:shiftly/features/payroll/domain/payslip_input.dart';

import 'report_employee_row.dart';

PayslipInput buildReportEmployeePayslip(
  ReportEmployeeRow row, {
  required String workspaceName,
  required String periodLabel,
}) => PayslipInput(
  workspaceName: workspaceName,
  employeeName: row.employee.name,
  periodLabel: periodLabel,
  currency: row.policy.currency,
  monthlySalary: row.employee.monthlySalary,
  payrollWorkDays: row.employee.payrollWorkDays,
  dailyRate: row.employee.dailyRate,
  hourlyRate: row.hourlyRate,
  workedMinutes: row.monthly?.workedMinutesMonth ?? row.metrics.workMinutes,
  overtimeMinutes:
      row.monthly?.overtimeMinutesMonth ??
      (row.metrics.extraMinutes + row.metrics.excessMinutes),
  absentDays: row.absentDays,
  lateCount: row.monthly?.lateCountMonth ?? row.metrics.late,
  lateMinutes: row.monthly?.lateMinutesMonth ?? row.metrics.lateMinutes,
  basePay: row.basePay,
  overtimePay: row.overtimePay,
  bonuses: row.bonuses,
  absenceDeduction: row.absenceDeduction,
  lateDeduction: row.lateDeduction,
  penalties: row.penalties,
  advances: row.advances,
  netPay: row.netPay,
);
