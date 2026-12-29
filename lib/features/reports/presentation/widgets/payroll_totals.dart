import 'package:shiftly/features/reports/domain/attendance_report.dart';

class PayrollTotals {
  PayrollTotals(List<ReportEmployeeRow> rows) {
    final currencies = <String?>{};
    for (final row in rows) {
      currencies.add(row.monthly?.currency);
      base += row.basePay;
      overtime += row.overtimePay;
      bonus += row.bonuses;
      deductions += row.deductions;
      hasAdvance |= row.advances > 0;
      advances += row.advances;
      net += row.netPay;
    }
    unit = currencies.length == 1 ? currencies.first : null;
    mixed = currencies.whereType<String>().length > 1;
    available = !mixed && rows.isNotEmpty;
  }
  late final String? unit;
  late final bool mixed, available;
  bool hasAdvance = false;
  double base = 0,
      overtime = 0,
      bonus = 0,
      deductions = 0,
      advances = 0,
      net = 0;
}
