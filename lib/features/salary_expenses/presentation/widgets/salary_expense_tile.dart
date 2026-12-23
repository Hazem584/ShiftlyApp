import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense.dart';

class SalaryExpenseTile extends StatelessWidget {
  const SalaryExpenseTile({
    required this.expense,
    required this.currency,
    required this.busy,
    required this.hidden,
    required this.plan,
    required this.onStop,
    required this.onTogglePaid,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final SalaryExpense expense;
  final String currency;
  final bool busy, hidden;
  final String plan;
  final VoidCallback onStop, onTogglePaid, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sub = [
      expense.customCategory ?? context.tr(expense.category.label),
      if (expense.spentOn != null)
        expense.spentOn!.toIso8601String().split('T').first,
      if (expense.dueOn != null)
        '${context.tr("Due date")} ${expense.dueOn!.toIso8601String().split("T").first}',
      if (expense.frequency == 'monthly' && expense.occurrences == null)
        context.tr('Until cancelled')
      else if (expense.frequency != null)
        '${context.tr(expense.frequency!)} ${expense.position}/${expense.occurrences}',
      context.tr(expense.isPaid ? 'Paid' : 'Planned'),
      if (!hidden && expense.note?.trim().isNotEmpty == true)
        expense.note!.trim(),
    ].join(' • ');
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: expense.isPaid,
          onChanged: busy ? null : (_) => onTogglePaid(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              expense.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: expense.isPaid ? TextDecoration.lineThrough : null,
              ),
            ),
            Text(
              hidden
                  ? '••••'
                  : '-${expense.amount.toStringAsFixed(2)} $currency',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: expense.isPaid ? colors.onSurfaceVariant : colors.error,
              ),
            ),
          ],
        ),
        subtitle: Text([sub, if (!hidden && plan.isNotEmpty) plan].join('\n')),
        trailing: PopupMenuButton<String>(
          enabled: !busy,
          onSelected: (value) {
            if (value == 'stop') onStop();
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (_) => [
            if (!hidden)
              PopupMenuItem(
                value: 'edit',
                child: Text(context.tr('Edit expense')),
              ),
            if (expense.seriesId != null)
              PopupMenuItem(
                value: 'stop',
                child: Text(context.tr('Stop future payments')),
              ),

            PopupMenuItem(
              value: 'delete',
              child: Text(context.tr('Delete expense')),
            ),
          ],
        ),
      ),
    );
  }
}
