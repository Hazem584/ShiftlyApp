import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_actions.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_rows.dart';

class EmployeeMyPayrollSheetState extends State<EmployeeMyPayrollSheet> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.summary, theme = Theme.of(context), colors = theme.colorScheme;
    final daily = s.effectiveDailyRate;
    String money(double v) => _hidden ? '••••••' : '${v.toStringAsFixed(2)} ${s.currency}';
    final accent = switch (s.payType) {
      PayType.daily => const Color(0xFFF59E0B),
      PayType.weekly => const Color(0xFF818CF8),
      PayType.monthly => colors.primary,
    };
    final rows = payrollRows(context, s, daily, hidden: _hidden);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('My salary & earnings'),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    context.tr(payTypeLabel(s.payType)),
                    style: theme.textTheme.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  key: const Key('toggle-salary-visibility'),
                  tooltip: context.tr(_hidden ? 'Show' : 'Hide'),
                  icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () { hapticSelection(); setState(() => _hidden = !_hidden); },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(context.tr('Net payable'), style: theme.textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(
                    money(s.netPayMonth),
                    style: theme.textTheme.headlineSmall?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
                  ),
                  if (s.projectedMonthlyPay > 0 && s.payType != PayType.monthly) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${context.tr('Estimated monthly')}: ${money(s.projectedMonthlyPay)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Flexible(child: Text(r.$1)), const SizedBox(width: 8), Flexible(child: Text(r.$2, textAlign: TextAlign.end))],
                ),
              ),
            const SizedBox(height: 16),
            payrollActions(context, s, widget.dashboard, daily),
          ],
        ),
      ),
    );
  }
}
