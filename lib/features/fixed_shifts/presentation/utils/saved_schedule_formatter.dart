import 'package:flutter/widgets.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/clock_time.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/saved_schedule.dart';

String savedScheduleLabel(BuildContext context, SavedSchedule schedule) {
  final start = schedule.fields['startMinute'] as int;
  final end = schedule.fields['endMinute'] as int;
  final locale = Localizations.localeOf(context).toString();
  final startText = ClockTime.minutes(start, locale: locale);
  final endText = ClockTime.minutes(end, locale: locale);
  final overnight = end <= start ? context.tr(' (ends next day)') : '';
  return '${schedule.name} · $startText – $endText$overnight';
}
