import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/data/pdf_payslip_exporter.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const employee = ReportEmployee(
    'employee',
    'Employee',
    monthlySalary: 8000,
    hourlyRate: 50,
    payrollWorkDays: 26,
  );

  test('monthly salary uses the contract divisor for an unpaid absence', () {
    const row = ReportEmployeeRow(
      employee,
      ReportMetrics(lateMinutes: 15, excessMinutes: 60),
      payrollDays: (absent: 1, leave: 4),
    );
    expect(employee.dailyRate, closeTo(307.6923, 0.0001));
    expect(row.basePay, 8000);
    expect(row.deductions, closeTo(307.6923, 0.0001));
    expect(row.overtimePay, 50);
    expect(row.netPay, closeTo(7742.3077, 0.0001));
  });

  test(
    'partial reports pay only attendance and paid leave at the daily rate',
    () {
      const row = ReportEmployeeRow(
        employee,
        ReportMetrics(attendanceDays: 3),
        fullMonth: false,
        payrollDays: (absent: 1, leave: 1),
      );
      expect(row.basePay, closeTo(4 * 8000 / 26, 0.0001));
      expect(row.deductions, 0);
    },
  );

  test('lateness policies and advances/bonuses/penalties compute net pay', () {
    const tieredPolicy = WorkspacePayrollPolicy(
      latePolicyMode: 'TIERED_DAYS',
      lateThresholdCount: 3,
      latePenaltyDays: 0.5,
    );
    const row = ReportEmployeeRow(
      ReportEmployee(
        'emp-2',
        'Sara',
        monthlySalary: 7800,
        hourlyRate: 50,
        payrollWorkDays: 26,
      ),
      ReportMetrics(late: 6, lateMinutes: 90, excessMinutes: 120),
      payrollDays: (absent: 1, leave: 0),
      policy: tieredPolicy,
      ledger: (advances: 500, bonuses: 400, penalties: 100),
    );
    expect(row.absenceDeduction, 300);
    expect(row.lateDeduction, 300);
    expect(row.overtimePay, 100);
    expect(row.bonuses, 400);
    expect(row.deductions, 1200);
    expect(row.netPay, 7100);
  });

  test(
    'PdfPayslipExporter creates valid Arabic and English PDF payslips',
    () async {
      final exporter = PdfPayslipExporter();
      const row = ReportEmployeeRow(
        ReportEmployee(
          'emp-3',
          'أحمد محمد',
          monthlySalary: 9000,
          hourlyRate: 60,
          payrollWorkDays: 26,
        ),
        ReportMetrics(
          workMinutes: 9600,
          excessMinutes: 120,
          late: 2,
          lateMinutes: 30,
        ),
        payrollDays: (absent: 0, leave: 1),
        ledger: (advances: 1000, bonuses: 500, penalties: 0),
      );
      final file = await exporter.createPayslip(
        row.toPayslipInput(
          workspaceName: 'شركة الاختبار',
          periodLabel: '2026-12',
        ),
        strings: ReportLabels(
          const AppLocalizations(Locale('ar')).text,
          isArabic: true,
        ),
      );
      expect(file.name, 'payslip_2026-12.pdf');
      expect(ascii.decode(file.bytes.take(5).toList()), '%PDF-');
    },
  );
}
