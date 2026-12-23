import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'payroll_period_lock_card_actions.dart';

class PayrollPeriodLockCardState extends PayrollPeriodLockCardActions {
  @override
  Widget build(BuildContext context) {
    if (repo == null) return const SizedBox.shrink();
    final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    final lock = locks.where((l) => l.key == key).firstOrNull;
    final locked = lock != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(
                    () => month = DateTime(month.year, month.month - 1),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${context.tr('Payroll month')}: $key',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(
                    () => month = DateTime(month.year, month.month + 1),
                  ),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (locked)
              OutlinedButton.icon(
                onPressed: busy ? null : () => toggleLock(true),
                icon: const Icon(Icons.lock_open_rounded),
                label: Text('${context.tr('Unlock payroll month')} ($key)'),
              )
            else
              FilledButton.icon(
                onPressed: busy ? null : () => toggleLock(false),
                icon: const Icon(Icons.lock_outline_rounded),
                label: Text(context.tr('Lock month & notify employees')),
              ),
          ],
        ),
      ),
    );
  }
}
