import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'compact_report_rows.dart';
import 'report_table.dart';

class ReportTableState extends State<ReportTable> {
  static const size = 10;
  int start = 0;
  @override
  Widget build(BuildContext context) {
    final count = widget.source.rowCount;
    final offset = start < count ? start : 0;
    final end = (offset + size).clamp(0, count);
    final rows = [for (var i = offset; i < end; i++) ?widget.source.getRow(i)];
    final local = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(widget.title, style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth < 560 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19) {
                  return compactReportRows(context, rows, widget.columns);
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowColor: WidgetStatePropertyAll(
                      theme.colorScheme.primaryContainer,
                    ),
                    columns: [
                      for (final t in widget.columns)
                        DataColumn(label: Text(context.tr(t))),
                    ],
                    rows: rows,
                  ),
                );
              },
            ),
            if (count > size)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    tooltip: local.previousPageTooltip,
                    onPressed: offset == 0
                        ? null
                        : () => setState(() => start = offset - size),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(local.pageRowsInfoTitle(offset + 1, end, count, false)),
                  IconButton(
                    tooltip: local.nextPageTooltip,
                    onPressed: end >= count
                        ? null
                        : () => setState(() => start = end),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
