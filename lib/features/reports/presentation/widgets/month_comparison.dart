import 'package:flutter/material.dart';

import '../../domain/attendance_report.dart';
import 'month_comparison_state.dart';

class MonthComparison extends StatefulWidget {
  const MonthComparison({required this.report, this.employee, super.key});
  final AttendanceReport report;
  final String? employee;
  @override
  State<MonthComparison> createState() => MonthComparisonState();
}
