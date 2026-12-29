import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/payroll_bands.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

import 'payroll_amount.dart';
import 'payroll_totals.dart';

class PayrollSummary extends StatelessWidget {
  const PayrollSummary({required this.rows, super.key});
  final List<ReportEmployeeRow> rows;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const secondary = TextStyle(fontSize: 14, color: EmployeeDesign.heroText);
    final t = PayrollTotals(rows);
    final unit = t.unit;
    final money = NumberFormat('#,##0.00', 'en');
    String sum(double amount) => t.available ? money.format(amount) : '—';
    final dark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: dark ? EmployeeDesign.heroDark : EmployeeDesign.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 20,
                color: EmployeeDesign.mint,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(context.tr('Net payable'), style: secondary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MotionEntry(
                key: ValueKey((t.net, unit, t.available)),
                child: Text(
                  sum(t.net),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (unit != null) Text(unit, style: secondary),
            ],
          ),
          if (t.available)
            PayrollBands(
              base: t.base,
              overtime: t.overtime,
              bonus: t.bonus,
              deductions: t.deductions,
              onHero: true,
            ),
          const SizedBox(height: 12),
          for (final (label, value) in [
            ('Base pay', sum(t.base)),
            ('Overtime pay', sum(t.overtime)),
            ('Bonuses', sum(t.bonus)),
            ('Total deductions', sum(t.deductions)),
            if (t.hasAdvance) ('Includes salary advances', sum(t.advances)),
          ])
            payrollAmount(context, label, value),
          if (t.mixed)
            Text(
              context.tr(
                'Select an employee to view amounts in their currency.',
              ),
              style: secondary,
            ),
        ],
      ),
    );
  }
}
