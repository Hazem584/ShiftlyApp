import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';

class PayrollEntryTile extends StatelessWidget {
  const PayrollEntryTile({
    required this.entry,
    required this.currency,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onCancel,
    super.key,
  });

  final PayrollEntry entry;
  final String currency;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBonus = entry.kind == 'BONUS';
    final sign = isBonus ? '+' : '-';
    final kindLabel = switch (entry.kind) {
      'BONUS' => 'Bonus',
      'PENALTY' => 'Administrative penalty',
      _ => 'Salary advance',
    };
    final statusLabel = switch (entry.status) {
      'APPROVED' => 'Approved',
      'REJECTED' => 'Rejected',
      _ => 'Pending',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isBonus
                      ? Icons.trending_up_rounded
                      : entry.kind == 'ADVANCE'
                      ? Icons.account_balance_wallet_outlined
                      : Icons.trending_down_rounded,
                  color: isBonus ? Colors.green : scheme.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.employeeName} · ${context.tr(kindLabel)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${entry.effectiveDate} · ${context.tr(statusLabel)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '$sign${entry.amount.toStringAsFixed(2)} $currency',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isBonus ? Colors.green : scheme.error,
                  ),
                ),
                if (entry.status == 'APPROVED')
                  IconButton(
                    tooltip: context.tr('Delete'),
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: busy ? null : onCancel,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(entry.reason),
            if (entry.status == 'PENDING') ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: busy ? null : onReject,
                    child: Text(context.tr('Reject')),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: busy ? null : onApprove,
                    child: Text(context.tr('Approve')),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
