import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/salary_expense.dart';

class SalaryExpenseTile extends StatelessWidget {
  const SalaryExpenseTile({
    required this.expense,
    required this.currency,
    required this.busy,
    required this.onTogglePaid,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final SalaryExpense expense;
  final String currency;
  final bool busy;
  final VoidCallback onTogglePaid;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sub = [
      context.tr(expense.category.label),
      context.tr(expense.isPaid ? 'Paid' : 'Planned'),
      if (expense.note?.trim().isNotEmpty == true) expense.note!.trim(),
    ].join(' • ');
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: expense.isPaid,
          onChanged: busy ? null : (_) => onTogglePaid(),
        ),
        title: Text(
          expense.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: expense.isPaid ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '-${expense.amount.toStringAsFixed(2)} $currency',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: expense.isPaid ? colors.onSurfaceVariant : colors.error,
              ),
            ),
            PopupMenuButton<String>(
              enabled: !busy,
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(context.tr('Edit expense')),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(context.tr('Delete expense')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
