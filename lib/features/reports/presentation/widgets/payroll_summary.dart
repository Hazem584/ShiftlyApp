import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

class PayrollSummary extends StatelessWidget {
  const PayrollSummary({required this.rows, super.key});
  final List<ReportEmployeeRow> rows;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const secondary = TextStyle(fontSize: 14, color: EmployeeDesign.heroText);
    final currency = rows.map((r) => r.monthly?.currency).toSet();
    final mixed = currency.whereType<String>().toSet().length > 1;
    final unit = currency.length == 1 ? currency.first : null;
    final money = NumberFormat('#,##0.00', 'en');
    String sum(double Function(ReportEmployeeRow) amount) =>
        mixed || rows.isEmpty
        ? '—'
        : money.format(rows.fold<double>(0, (n, r) => n + amount(r)));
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
              Text(
                sum((r) => r.netPay),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (unit != null) Text(unit, style: secondary),
            ],
          ),
          const Divider(height: 26, color: Color(0xff414966)),
          for (final (label, value) in [
            ('Base pay', sum((r) => r.basePay)),
            ('Overtime pay', sum((r) => r.overtimePay)),
            ('Bonuses', sum((r) => r.bonuses)),
            ('Total deductions', sum((r) => r.deductions)),
            if (rows.any((r) => r.advances > 0))
              ('Includes salary advances', sum((r) => r.advances)),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(context.tr(label), style: secondary),
                    Text(
                      value,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (mixed)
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
