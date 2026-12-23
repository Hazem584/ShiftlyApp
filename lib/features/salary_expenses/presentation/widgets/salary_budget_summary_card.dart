import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';

import '../cubit/salary_expenses_state.dart';
import 'budget_privacy_notice.dart';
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
    final money = state.money;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            budgetPrivacyNotice(context),
            const SizedBox(height: 16),
            Text(
              context.tr(
                state.isOverBudget
                    ? 'Over budget by'
                    : state.cycle?.received == null
                    ? 'Expected after commitments'
                    : 'After commitments',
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
                value: state.hidden ? 0 : ratio,
                minHeight: 8,
                color: accent,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              state.hidden
                  ? '••••'
                  : '${(ratio * 100).round()}% ${context.tr('allocated')}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 24),
            buildSalaryBudgetTotalsRow(
              context,
              netPayableText: money(state.budget),
              totalExpensesText: money(state.allocated),
              accent: accent,
            ),
          ],
        ),
      ),
    );
  }
}
