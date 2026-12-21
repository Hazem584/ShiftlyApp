import 'package:flutter/material.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

import 'attendance_reports_screen_state.dart';

class AttendanceReportsScreen extends StatefulWidget {
  const AttendanceReportsScreen({super.key, this.exporter, this.fileDelivery});
  final ReportExporter? exporter;
  final ReportFileDelivery? fileDelivery;

  @override
  State<AttendanceReportsScreen> createState() =>
      AttendanceReportsScreenState();
}
