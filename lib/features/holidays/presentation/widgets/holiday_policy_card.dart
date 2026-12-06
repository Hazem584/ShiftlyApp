import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';

class HolidayPolicyCard extends StatelessWidget {
  const HolidayPolicyCard({
    required this.policy,
    required this.busy,
    required this.onChanged,
    required this.onSave,
    required this.onImport,
    super.key,
  });

  final HolidayPolicyModel policy;
  final bool busy;
  final ValueChanged<HolidayPolicyModel> onChanged;
  final VoidCallback onSave;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Regional holiday policy'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: policy.countryCode,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.tr('Country / region')),
              items: [
                for (final c in kSupportedHolidayCountries)
                  DropdownMenuItem(value: c.$1, child: Text(context.tr(c.$2))),
              ],
              onChanged: busy
                  ? null
                  : (v) {
                      if (v != null) onChanged(policy.copyWith(countryCode: v));
                    },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Paid holiday by default')),
              subtitle: Text(context.tr('Do not deduct absence if employee is off')),
              value: policy.holidayDefaultPaid,
              onChanged: busy
                  ? null
                  : (v) => onChanged(policy.copyWith(holidayDefaultPaid: v)),
            ),
            DropdownButtonFormField<double>(
              initialValue: const [1.0, 1.5, 2.0, 3.0].contains(policy.holidayWorkMultiplier) ? policy.holidayWorkMultiplier : 2.0,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.tr('Pay multiplier when worked')),
              items: [
                DropdownMenuItem(value: 1.0, child: Text(context.tr('1x (Normal day)'))),
                DropdownMenuItem(value: 1.5, child: Text(context.tr('1.5x (Time and a half)'))),
                DropdownMenuItem(value: 2.0, child: Text(context.tr('2x (Double pay)'))),
                DropdownMenuItem(value: 3.0, child: Text(context.tr('3x (Triple pay)'))),
              ],
              onChanged: busy ? null : (v) { if (v != null) onChanged(policy.copyWith(holidayWorkMultiplier: v)); },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onImport,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(context.tr('Import official')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy ? null : onSave,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(context.tr('Save policy')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
