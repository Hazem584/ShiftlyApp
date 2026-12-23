import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'payroll_policy_dialog_actions.dart';

class PayrollPolicyDialogState extends PayrollPolicyDialogActions {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Lateness policy')),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...options(context),
              if (mode == 'HOURLY_RATE') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: multiplier,
                  enabled: !saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.tr(
                      'Lateness multiplier (e.g. 1.0 or 1.5)',
                    ),
                  ),
                ),
              ],
              if (mode == 'TIERED_DAYS') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: threshold,
                  enabled: !saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Every N late arrivals in month'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(context.tr('Deduct from daily rate:')),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in [
                      (0.25, '0.25 day'),
                      (0.50, '0.5 day'),
                      (1.00, '1 full day'),
                    ])
                      ChoiceChip(
                        label: Text(context.tr(d.$2)),
                        selected: (penaltyDays - d.$1).abs() < 0.01,
                        onSelected: saving
                            ? null
                            : (_) => setState(() => penaltyDays = d.$1),
                      ),
                  ],
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(
                  context.tr(error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          key: const Key('save-lateness-policy'),
          onPressed: saving ? null : save,
          child: Text(context.tr(saving ? 'Saving…' : 'Save')),
        ),
      ],
    );
  }
}
