import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class CreateHolidayResult {
  const CreateHolidayResult({
    required this.name,
    required this.date,
    required this.isPaid,
    required this.workPayMultiplier,
  });
  final String name;
  final String date;
  final bool isPaid;
  final double workPayMultiplier;
}

Future<CreateHolidayResult?> showCreateHolidayDialog(
  BuildContext context, {
  required bool defaultPaid,
  required double defaultMultiplier,
}) {
  final nameCtrl = TextEditingController();
  var selectedDate = DateTime.now();
  var isPaid = defaultPaid;
  var multiplier = const [1.0, 1.5, 2.0, 3.0].contains(defaultMultiplier)
      ? defaultMultiplier
      : 2.0;

  return showDialog<CreateHolidayResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final dateStr =
            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
        return AlertDialog(
          title: Text(ctx.tr('Add public holiday')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: ctx.tr('Holiday name')),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(ctx.tr('Date')),
                  subtitle: Text(dateStr),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null && ctx.mounted) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.tr('Paid holiday')),
                  value: isPaid,
                  onChanged: (v) => setState(() => isPaid = v),
                ),
                DropdownButtonFormField<double>(
                  initialValue: multiplier,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: ctx.tr('Pay multiplier when worked')),
                  items: [
                    DropdownMenuItem(value: 1.0, child: Text(ctx.tr('1x (Normal day)'))),
                    DropdownMenuItem(value: 1.5, child: Text(ctx.tr('1.5x (Time and a half)'))),
                    DropdownMenuItem(value: 2.0, child: Text(ctx.tr('2x (Double pay)'))),
                    DropdownMenuItem(value: 3.0, child: Text(ctx.tr('3x (Triple pay)'))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => multiplier = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.tr('Cancel'))),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().length < 2) return;
                Navigator.of(ctx).pop(CreateHolidayResult(
                  name: nameCtrl.text.trim(), date: dateStr, isPaid: isPaid, workPayMultiplier: multiplier,
                ));
              },
              child: Text(ctx.tr('Save')),
            ),
          ],
        );
      },
    ),
  ).whenComplete(nameCtrl.dispose);
}
