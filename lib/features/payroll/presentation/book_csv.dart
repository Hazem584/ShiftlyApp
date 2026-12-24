import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'book_cubit.dart';

String csvCell(Object? item) {
  var text = item?.toString() ?? '';
  if (RegExp(r'^\s*[=+@-]').hasMatch(text)) text = "'$text";
  return '"${text.replaceAll('"', '""')}"';
}

Future<void> bookCsv(BuildContext ctx, List<PayData> rows) async {
  final delivery = ctx.read<ReportFileDelivery?>();
  if (delivery == null) return;
  final fields = [
    'basePayMonth',
    'overtimePayMonth',
    'bonusesMonth',
    'advancesMonth',
    'penaltiesMonth',
    'deductionsMonth',
    'netPayMonth',
    'paid',
  ];
  final lines = [
    [
      'Employee',
      'Start date',
      'End date',
      'Payday',
      'Wage basis',
      ...fields,
      'Status',
    ].map((v) => csvCell(ctx.tr(v))).join(','),
    for (final r in rows)
      [
        r['name'],
        r['dates']?['start'],
        r['dates']?['end'],
        r['dates']?['payday'],
        r['rule']?['unit'],
        for (final k in fields) r[k],
        r['status'],
      ].map(csvCell).join(','),
  ];
  try {
    await delivery.deliver(
      ReportExportFile(
        Uint8List.fromList(utf8.encode('\uFEFF${lines.join("\r\n")}')),
        'payroll.csv',
        'text/csv',
      ),
      origin: const ReportShareOrigin(0, 0, 1, 1),
      isCurrent: () => ctx.mounted,
    );
  } catch (_) {
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: Text(ctx.tr('Unable to export report. Try again.'))),
      );
    }
  }
}
