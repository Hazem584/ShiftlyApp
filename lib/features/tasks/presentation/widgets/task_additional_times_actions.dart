import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

DateTime nextTaskAlarmAfter(
  DateTime primary,
  List<DateTime> dates, {
  required int days,
}) {
  final last = [primary, ...dates]..sort((a, b) => a.compareTo(b));
  final v = last.last.toLocal();
  return DateTime(v.year, v.month, v.day + days, v.hour, v.minute);
}

Widget buildTaskAdditionalTimesActions(
  BuildContext context, {
  required bool canAdd,
  required VoidCallback onPick,
  required VoidCallback onAddDay,
  required VoidCallback onAddWeek,
}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    OutlinedButton.icon(
      key: const Key('add-task-alarm'),
      onPressed: canAdd ? onPick : null,
      icon: const Icon(Icons.add_alarm_rounded),
      label: Text(context.tr('Add alarm time')),
    ),
    TextButton.icon(
      key: const Key('add-task-day'),
      onPressed: canAdd ? onAddDay : null,
      icon: const Icon(Icons.today_rounded),
      label: Text(context.tr('Add next day')),
    ),
    TextButton.icon(
      key: const Key('add-task-week'),
      onPressed: canAdd ? onAddWeek : null,
      icon: const Icon(Icons.date_range_rounded),
      label: Text(context.tr('Add next week')),
    ),
  ],
);
