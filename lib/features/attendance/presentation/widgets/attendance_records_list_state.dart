import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/review_queue.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_highlight.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_record_card.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_data_table.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_records_list.dart';

class AttendanceRecordsListState extends State<AttendanceRecordsList> {
  Set<String> _changed = {};

  @override
  void didUpdateWidget(AttendanceRecordsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.records, widget.records)) return;
    final previous = {for (final r in oldWidget.records) r.id: r};
    _changed = {
      if (widget.highlightUpdates && oldWidget.highlightUpdates)
        for (final record in widget.records)
          if (previous[record.id]?.clockInAt != record.clockInAt ||
              previous[record.id]?.clockOutAt != record.clockOutAt)
            record.id,
    };
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.records,
        timezone = widget.timezone,
        title = widget.title;
    final onTap = widget.onTap, trailing = widget.trailing;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr(title),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          if (constraints.maxWidth >= 680 &&
              MediaQuery.textScalerOf(context).scale(14) < 20)
            AttendanceRecordsDataTable(
              records: records,
              changed: _changed,
              timezone: timezone,
              onTap: onTap,
              trailing: trailing,
            )
          else if (trailing != null)
            ReviewQueue(
              cards: [
                for (final record in records)
                  AttendanceRecordCard(
                    key: ValueKey(record.id),
                    record: record,
                    timezone: timezone,
                    onTap: onTap == null ? null : () => onTap(record),
                    trailing: trailing(record),
                  ),
              ],
            )
          else
            for (final record in records) ...[
              AttendanceHighlight(
                key: ValueKey(record.id),
                record: record,
                changed: _changed.contains(record.id),
                child: AttendanceRecordCard(
                  record: record,
                  timezone: timezone,
                  onTap: onTap == null ? null : () => onTap(record),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
