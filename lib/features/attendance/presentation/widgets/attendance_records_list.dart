import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_list_state.dart';

class AttendanceRecordsList extends StatefulWidget {
  const AttendanceRecordsList({
    required this.records,
    required this.timezone,
    this.title = 'Recent Attendance',
    this.highlightUpdates = false,
    this.onTap,
    this.trailing,
    super.key,
  });

  final List<AttendanceRecordApi> records;
  final bool highlightUpdates;
  final String timezone;
  final String title;
  final ValueChanged<AttendanceRecordApi>? onTap;
  final Widget Function(AttendanceRecordApi record)? trailing;

  @override
  State<AttendanceRecordsList> createState() => AttendanceRecordsListState();
}
