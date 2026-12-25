import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

Future<void> showReportEmployeePayslipSheet(
  BuildContext context,
  ReportEmployeeRow row,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ReportEmployeePayslipSheet(row: row),
);

class ReportEmployeePayslipSheet extends StatelessWidget {
  const ReportEmployeePayslipSheet({required this.row, super.key});
  final ReportEmployeeRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final money = NumberFormat('#,##0.00', 'en');
    final unit = row.monthly?.currency ?? 'EGP';
    final otHours =
        ((row.metrics.extraMinutes + row.metrics.excessMinutes) / 60)
            .toStringAsFixed(1);
    final workedHours = (row.metrics.workMinutes / 60).toStringAsFixed(1);
    final items = <(String, String, Color?)>[
      ('Attendance days', '${row.metrics.attendanceDays}', null),
      ('Worked hours', '${workedHours}h', null),
      ('Overtime hours', '${otHours}h', const Color(0xFF34D399)),
      ('Base pay', '${money.format(row.basePay)} $unit', null),
      (
        'Overtime pay',
        '+${money.format(row.overtimePay)} $unit',
        const Color(0xFF34D399),
      ),
      (
        'Bonuses',
        '+${money.format(row.bonuses)} $unit',
        const Color(0xFF34D399),
      ),
      ('Salary advances', '-${money.format(row.advances)} $unit', colors.error),
      (
        'Total deductions',
        '-${money.format(row.deductions)} $unit',
        colors.error,
      ),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                row.employee.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${context.tr(payTypeLabel(row.employee.payType))} · ${context.tr('Daily rate')}: ${money.format(row.employee.dailyRate)} $unit',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      context.tr('Net payable'),
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${money.format(row.netPay)} $unit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final (label, val, tint) in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(label),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        val,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.tr('Close')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
