import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/features/team_work/domain/attendance_overtime_preview.dart';

class ManagerOvertimeAdjuster extends StatelessWidget {
  const ManagerOvertimeAdjuster({
    super.key,
    required this.preview,
    required this.busy,
    required this.manager,
    required this.controller,
  });
  final AttendanceOvertimePreview preview;
  final bool busy, manager;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    String duration(int minutes) => workDuration(minutes, arabic: arabic);
    final suggested = preview.afterShift + preview.unusedBreak;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        spacing: 6,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('After shift: {duration}', {
              'duration': duration(preview.afterShift),
            }),
          ),
          Text(
            context.tr('Unused break: {duration}', {
              'duration': duration(preview.unusedBreak),
            }),
          ),
          Text(
            context.tr('Calculated overtime: {duration}', {
              'duration': duration(suggested),
            }),
          ),
          if (manager)
            TextFormField(
              key: const Key('attendance-overtime-total'),
              controller: controller,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: context.tr('Total overtime (minutes)'),
                hintText: '$suggested',
                helperText: context.tr(
                  'Leave blank to calculate automatically',
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return null;
                final minutes = int.tryParse(value);
                return minutes != null && minutes <= preview.elapsed
                    ? null
                    : context.tr(
                        'Total overtime cannot exceed the attendance period.',
                      );
              },
            ),
        ],
      ),
    );
  }
}
