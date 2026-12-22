import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entries_data_table.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entry_tile.dart';
import 'package:shiftly/features/payroll/presentation/payroll_period_lock_card.dart';

Widget buildManagerPayrollEntriesBody({
  required BuildContext context,
  required String workspaceId,
  required String currency,
  required String filter,
  required bool loading,
  required bool busy,
  required String? error,
  required List<PayrollEntry> visible,
  required Future<void> Function() onRefresh,
  required ValueChanged<String> onFilterChanged,
  required Future<void> Function(String, String) onReview,
  required Future<void> Function(String) onCancel,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 900;
  return RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      children: [
        PayrollPeriodLockCard(workspaceId: workspaceId, onChanged: onRefresh),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in const [
              ('ALL', 'All'),
              ('PENDING', 'Pending'),
              ('ADVANCE', 'Salary advances'),
              ('BONUS', 'Bonuses'),
              ('PENALTY', 'Penalties'),
            ])
              ChoiceChip(
                label: Text(context.tr(f.$2)),
                selected: filter == f.$1,
                onSelected: (_) => onFilterChanged(f.$1),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (loading) const AppContentLoading(rows: 3),
        if (error != null)
          Text(
            context.tr(error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (!loading && error == null && visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(context.tr('No payroll entries recorded yet.')),
            ),
          ),
        if (!loading && visible.isNotEmpty)
          if (isWide)
            PayrollEntriesDataTable(
              entries: visible,
              currency: currency,
              busy: busy,
              onApprove: (id) => onReview(id, 'APPROVED'),
              onReject: (id) => onReview(id, 'REJECTED'),
              onCancel: onCancel,
            )
          else
            for (final entry in visible) ...[
              PayrollEntryTile(
                entry: entry,
                currency: currency,
                busy: busy,
                onApprove: () => onReview(entry.id, 'APPROVED'),
                onReject: () => onReview(entry.id, 'REJECTED'),
                onCancel: () => onCancel(entry.id),
              ),
              const SizedBox(height: 10),
            ],
      ],
    ),
  );
}
