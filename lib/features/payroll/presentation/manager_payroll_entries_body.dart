import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entries_data_table.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entries_filter_chips.dart';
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
  final showList = !loading && visible.isNotEmpty && !isWide;
  return RefreshIndicator(
    onRefresh: onRefresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, showList ? 0 : 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PayrollPeriodLockCard(
                  workspaceId: workspaceId,
                  onChanged: onRefresh,
                ),
                buildPayrollEntriesFilterChips(
                  context: context,
                  filter: filter,
                  onFilterChanged: onFilterChanged,
                ),
                const SizedBox(height: 16),
                if (loading) const AppContentLoading(rows: 3),
                if (error != null)
                  Text(
                    context.tr(error),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (!loading && error == null && visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        context.tr('No payroll entries recorded yet.'),
                      ),
                    ),
                  ),
                if (!loading && visible.isNotEmpty && isWide)
                  PayrollEntriesDataTable(
                    entries: visible,
                    currency: currency,
                    busy: busy,
                    onApprove: (id) => onReview(id, 'APPROVED'),
                    onReject: (id) => onReview(id, 'REJECTED'),
                    onCancel: onCancel,
                  ),
              ],
            ),
          ),
        ),
        if (showList)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (_, index) {
                final entry = visible[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PayrollEntryTile(
                    entry: entry,
                    currency: currency,
                    busy: busy,
                    onApprove: () => onReview(entry.id, 'APPROVED'),
                    onReject: () => onReview(entry.id, 'REJECTED'),
                    onCancel: () => onCancel(entry.id),
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );
}
