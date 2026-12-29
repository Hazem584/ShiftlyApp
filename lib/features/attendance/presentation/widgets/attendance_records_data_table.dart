import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_data_row.dart';

class AttendanceRecordsDataTable extends StatelessWidget {
  const AttendanceRecordsDataTable({
    required this.records,
    required this.timezone,
    this.changed = const {},
    this.onTap,
    this.trailing,
    super.key,
  });

  final List<AttendanceRecordApi> records;
  final Set<String> changed;
  final String timezone;
  final ValueChanged<AttendanceRecordApi>? onTap;
  final Widget Function(AttendanceRecordApi record)? trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            showCheckboxColumn: false,
            columns: [
              for (final label in [
                'Employee',
                'Clock in',
                'Clock out',
                'Worked',
                'Status',
              ])
                DataColumn(label: Text(context.tr(label))),
              if (trailing != null)
                DataColumn(label: Text(context.tr('Actions'))),
            ],
            rows: [
              for (final record in records)
                buildAttendanceRecordsDataRow(
                  context,
                  record,
                  timezone,
                  changed: changed.contains(record.id),
                  onTap: onTap == null ? null : () => onTap!(record),
                  trailing: trailing?.call(record),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
