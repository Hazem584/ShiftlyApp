import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';

class PayrollEntriesDataTable extends StatelessWidget {
  const PayrollEntriesDataTable({
    required this.entries,
    required this.currency,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onCancel,
    super.key,
  });

  final List<PayrollEntry> entries;
  final String currency;
  final bool busy;
  final ValueChanged<String> onApprove;
  final ValueChanged<String> onReject;
  final ValueChanged<String> onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text(context.tr('Employee'))),
            DataColumn(label: Text(context.tr('Type'))),
            DataColumn(label: Text(context.tr('Amount'))),
            DataColumn(label: Text(context.tr('Date'))),
            DataColumn(label: Text(context.tr('Status'))),
            DataColumn(label: Text(context.tr('Actions'))),
          ],
          rows: [
            for (final e in entries)
              DataRow(
                cells: [
                  DataCell(Text(e.employeeName, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(context.tr(e.kind == 'BONUS' ? 'Bonus' : (e.kind == 'PENALTY' ? 'Administrative penalty' : 'Salary advance')))),
                  DataCell(Text('${e.kind == 'BONUS' ? '+' : '-'}${e.amount.toStringAsFixed(2)} $currency', style: TextStyle(fontWeight: FontWeight.w700, color: e.kind == 'BONUS' ? Colors.green : scheme.error))),
                  DataCell(Text(e.effectiveDate)),
                  DataCell(Text(context.tr(e.status == 'APPROVED' ? 'Approved' : (e.status == 'REJECTED' ? 'Rejected' : 'Pending')))),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (e.status == 'PENDING') ...[
                        TextButton(onPressed: busy ? null : () => onApprove(e.id), child: Text(context.tr('Approve'))),
                        TextButton(onPressed: busy ? null : () => onReject(e.id), child: Text(context.tr('Reject'))),
                      ] else if (e.status == 'APPROVED')
                        IconButton(tooltip: context.tr('Delete'), icon: const Icon(Icons.delete_outline, size: 20), onPressed: busy ? null : () => onCancel(e.id)),
                    ],
                  )),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
