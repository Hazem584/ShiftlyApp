import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';

List<Widget> bookTable(
  BuildContext ctx,
  List<PayData> rows,
  bool payments,
  Set<String> selected,
  ValueChanged<String> toggle,
  ValueChanged<PayData> show,
) {
  final fields = [
    'basePayMonth',
    'overtimePayMonth',
    'deductionsMonth',
    'netPayMonth',
    'paid',
  ];

  return [
    SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          for (final k in [
            'Employee',
            'Wage basis',
            ...fields,
            'Status',
            'Details',
          ])
            DataColumn(label: Text(ctx.tr(k))),
        ],
        rows: [
          for (final r in rows)
            DataRow(
              selected: selected.contains(r['memberId']),
              onSelectChanged: payments ? null : (_) => toggle(r['memberId']),
              cells: [
                DataCell(Text(r['name']), onTap: () => show(r)),
                DataCell(Text(ctx.tr(r['rule']?['unit'] ?? 'Not set'))),
                for (final k in fields) DataCell(Text(cash(r[k]))),
                DataCell(Text(ctx.tr(r['status']))),
                DataCell(const Icon(Icons.open_in_new), onTap: () => show(r)),
              ],
            ),
        ],
      ),
    ),
  ];
}
