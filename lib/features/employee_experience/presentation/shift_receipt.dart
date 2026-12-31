import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/success_mark.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/flexible_attendance.dart';

class ShiftReceipt extends StatelessWidget {
  const ShiftReceipt(this.record, this.zone, {super.key});
  final FlexibleAttendance record;
  final String zone;
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final seconds = record.breakState?.consumedSeconds;
    String duration(int? value) => value == null
        ? '—'
        : workDuration(value, arabic: locale.languageCode == 'ar');
    String stamp(DateTime? date) =>
        WorkspaceTime.time(date, zone, locale: locale.toString());
    const notes = [
      'Great work today!',
      'Another shift complete',
      'Thanks for your effort',
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SuccessMark(size: 52),
            Text(
              context.tr('Shift completed'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(context.tr(notes[record.id.hashCode % notes.length])),
            const SizedBox(height: 16),
            for (final pair in [
              ('Arrival time', stamp(record.clockInAt)),
              ('Departure time', stamp(record.clockOutAt)),
              (
                'Worked time',
                duration(record.netWorkedMinutes ?? record.workedMinutes),
              ),
              (
                'Break duration',
                duration(seconds == null ? null : seconds ~/ 60),
              ),
              ('Overtime', duration(record.overtimeMinutes)),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(child: Text(context.tr(pair.$1))),
                    Flexible(
                      child: Text(
                        pair.$2,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.tr('Done')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
