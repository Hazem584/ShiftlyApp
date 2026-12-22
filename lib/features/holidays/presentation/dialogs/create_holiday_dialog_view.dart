import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

const _holidayMultiplierOptions = [
  (1.0, '1x (Normal day)'),
  (1.5, '1.5x (Time and a half)'),
  (2.0, '2x (Double pay)'),
  (3.0, '3x (Triple pay)'),
];

Widget buildCreateHolidayDialogView({
  required BuildContext context,
  required TextEditingController nameCtrl,
  required String? nameError,
  required String dateStr,
  required bool isPaid,
  required double multiplier,
  required VoidCallback onNameChanged,
  required VoidCallback onPickDate,
  required ValueChanged<bool> onPaidChanged,
  required ValueChanged<double> onMultiplierChanged,
  required VoidCallback onSave,
}) {
  return AlertDialog(
    title: Text(context.tr('Add public holiday')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameCtrl,
            onChanged: (_) => onNameChanged(),
            decoration: InputDecoration(
              labelText: context.tr('Holiday name'),
              errorText: nameError == null ? null : context.tr(nameError),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(context.tr('Date')),
            subtitle: Text(dateStr),
            onTap: onPickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Paid holiday')),
            value: isPaid,
            onChanged: onPaidChanged,
          ),
          DropdownButtonFormField<double>(
            initialValue: multiplier,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.tr('Pay multiplier when worked'),
            ),
            items: [
              for (final option in _holidayMultiplierOptions)
                DropdownMenuItem(
                  value: option.$1,
                  child: Text(context.tr(option.$2)),
                ),
            ],
            onChanged: (v) {
              if (v != null) onMultiplierChanged(v);
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(onPressed: onSave, child: Text(context.tr('Save'))),
    ],
  );
}
