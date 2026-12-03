import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/active_template_selector.dart';

const _weekdayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

Widget buildAssignmentFormContent({
  required BuildContext context,
  required String timezone,
  required bool busy,
  required List<ShiftTemplate>? templates,
  required String? templateId,
  required Set<int> days,
  required DateTime date,
  required String? error,
  required VoidCallback onLoadTemplates,
  required ValueChanged<String?> onTemplateChanged,
  required void Function(int day, bool selected) onDayToggled,
  required VoidCallback onPickDate,
}) {
  final dateText = WorkspaceTime.localDateKey(
    year: date.year,
    month: date.month,
    day: date.day,
  );
  return SizedBox(
    width: 480,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Choose the shift, working days, and start date for this employee.',
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (templates == null)
          TextButton.icon(
            onPressed: busy ? null : onLoadTemplates,
            icon: const Icon(Icons.refresh),
            label: Text(context.tr('Load / retry templates')),
          )
        else if (templates.isEmpty)
          Text(context.tr('No active templates. Create one first.'))
        else
          ActiveTemplateSelector(
            templates: templates,
            value: templateId,
            onChanged: busy ? null : onTemplateChanged,
          ),
        const SizedBox(height: 16),
        Text(
          context.tr('Working days'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 0; day < 7; day++)
              FilterChip(
                key: Key('weekday-$day'),
                label: Text(context.tr(_weekdayLabels[day])),
                selected: days.contains(day),
                onSelected: busy ? null : (sel) => onDayToggled(day, sel),
              ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: busy ? null : onPickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(
            context.tr('Start date: {value1}', {'value1': dateText}),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            context.tr(error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    ),
  );
}

Future<bool?> showConfirmAssignmentDialog({
  required BuildContext context,
  required String templateName,
  required String dateKey,
  required String timezone,
}) => showDialog<bool>(
  context: context,
  builder: (c) => AlertDialog(
    title: Text(context.tr('Confirm shift schedule')),
    content: Text(
      context.tr('{value1}\nStart date: {value2}', {
        'value1': templateName,
        'value2': dateKey,
      }),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(c, false),
        child: Text(context.tr('Back')),
      ),
      FilledButton(
        key: const Key('confirm-work-pattern'),
        onPressed: () => Navigator.pop(c, true),
        child: Text(context.tr('Save schedule')),
      ),
    ],
  ),
);
