import 'package:flutter/material.dart';

import '../domain/payslip_input.dart';
import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'payslip_export_action.dart';

Future<void> periodSlip(BuildContext ctx, BookCubit c, PayData r) {
  final rules = r['rule'] as PayData;
  final rate = simulateRate(rules);
  final days = payRows(r['days']);
  double value(String k) => (r[k] as num).toDouble();
  return exportPayslipPdf(
    ctx,
    PayslipInput(
      workspaceName: c.name,
      employeeName: r['name'],
      periodLabel: '${r["dates"]["start"]} — ${r["dates"]["end"]}',
      currency: r['month']['currency'],
      payrollWorkDays: rules['divisor'],
      dailyRate: rate.daily,
      hourlyRate: rate.hourly,
      workedMinutes: days.fold<int>(0, (s, d) => s + (d['minutes'] as int)),
      overtimeMinutes: r['overtimeMinutesMonth'],
      absentDays: days.where((d) => d['status'] == 'ABSENT').length,
      lateCount: days.where((d) => d['status'] == 'LATE').length,
      lateMinutes: days.fold<int>(
        0,
        (s, d) => s + (d['lateMinutes'] as int? ?? 0),
      ),
      basePay: value('basePayMonth'),
      overtimePay: value('overtimePayMonth'),
      bonuses: value('bonusesMonth'),
      absenceDeduction: value('absenceDeductionMonth'),
      lateDeduction: value('lateDeductionMonth'),
      penalties: value('penaltiesMonth'),
      advances: value('advancesMonth'),
      netPay: value('netPayMonth'),
    ),
  );
}
