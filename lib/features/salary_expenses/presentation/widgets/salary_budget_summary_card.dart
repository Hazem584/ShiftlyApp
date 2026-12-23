import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';

import '../cubit/salary_expenses_state.dart';
import 'salary_budget_totals_row.dart';

class SalaryBudgetSummaryCard extends StatelessWidget {
  const SalaryBudgetSummaryCard({required this.state, super.key});
  final SalaryExpensesState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = AppPalette.of(context);
    final ratio = state.spentRatio;
    final accent = state.isOverBudget
        ? palette.error
        : ratio >= 0.8
        ? palette.warning
        : palette.success;
    String money(double v) => '${v.toStringAsFixed(2)} ${state.currency}';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: colors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.tr(
                      'Personal only — hidden from managers and does not change your payslip',
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              context.tr(
                state.isOverBudget
                    ? 'Over budget by'
                    : 'Remaining after expenses',
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              money(state.remaining.abs()),
              key: const Key('salary-expenses-remaining'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                color: accent,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(ratio * 100).round()}% ${context.tr('allocated')}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 24),
            buildSalaryBudgetTotalsRow(
              context,
              netPayableText: money(state.netPayable),
              totalExpensesText: money(state.totalExpenses),
              accent: accent,
            ),
          ],
        ),
      ),
    );
  }
}
