import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/widgets/report_employee_payslip_sheet.dart';

class ReportPayrollEmployeeCard extends StatelessWidget {
  const ReportPayrollEmployeeCard({required this.row, super.key});
  final ReportEmployeeRow row;

  String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final money = NumberFormat('#,##0.00', 'en');
    final unit = row.monthly?.currency ?? 'EGP';
    final accent = switch (row.employee.payType) {
      PayType.daily => const Color(0xFFF59E0B),
      PayType.weekly => const Color(0xFF818CF8),
      PayType.monthly => colors.primary,
    };
    final ot = ((row.metrics.extraMinutes + row.metrics.excessMinutes) / 60)
        .toStringAsFixed(1);
    return Card(
      margin: EdgeInsets.zero,
      child: MergeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            hapticSelection();
            showReportEmployeePayslipSheet(context, row);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: accent.withValues(alpha: 0.14),
                      foregroundColor: accent,
                      child: Text(_initials(row.employee.name)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        row.employee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.tr(payTypeLabel(row.employee.payType)),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${row.metrics.attendanceDays}d · OT ${ot}h · -${money.format(row.deductions)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('Net payable'),
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    Text(
                      '${money.format(row.netPay)} $unit',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
