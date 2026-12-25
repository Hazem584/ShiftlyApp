import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/widgets/payroll_summary.dart';
import 'package:shiftly/features/reports/presentation/widgets/report_payroll_employee_card.dart';

class ReportPayrollTab extends StatelessWidget {
  const ReportPayrollTab({
    super.key,
    required this.rows,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final List<ReportEmployeeRow> rows;
  final PayType? selectedType;
  final ValueChanged<PayType?> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final filtered = selectedType == null
        ? rows
        : rows.where((r) => r.employee.payType == selectedType).toList();
    int countOf(PayType type) =>
        rows.where((r) => r.employee.payType == type).length;
    return Column(
      key: const ValueKey('report-tab-payroll'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        PayrollSummary(rows: filtered),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text('${context.tr('All')} (${rows.length})'),
              selected: selectedType == null,
              onSelected: (_) {
                hapticSelection();
                onTypeChanged(null);
              },
            ),
            for (final type in PayType.values)
              ChoiceChip(
                label: Text(
                  '${context.tr(payTypeLabel(type))} (${countOf(type)})',
                ),
                selected: selectedType == type,
                onSelected: (_) {
                  hapticSelection();
                  onTypeChanged(type);
                },
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.payments_outlined,
            title: 'No matching employees',
            message: 'Try another pay schedule filter.',
          )
        else
          for (final row in filtered) ...[
            ReportPayrollEmployeeCard(row: row),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
