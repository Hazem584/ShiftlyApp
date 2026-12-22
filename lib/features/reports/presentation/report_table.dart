import 'package:flutter/material.dart';

import 'report_table_state.dart';

class ReportTable extends StatefulWidget {
  const ReportTable({
    required this.title,
    required this.columns,
    required this.source,
    super.key,
  });
  final String title;
  final List<String> columns;
  final DataTableSource source;
  @override
  State<ReportTable> createState() => ReportTableState();
}
