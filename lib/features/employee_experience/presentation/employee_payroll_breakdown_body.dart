import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/attendance/domain/entities/attendance_record_api.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_helpers.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_list.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_formula_banner.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

class EmployeePayrollBreakdownBody extends StatelessWidget {
  const EmployeePayrollBreakdownBody({
    super.key,
    required this.kind,
    required this.summary,
    required this.dailyRate,
    required this.hidden,
    required this.loading,
    required this.error,
    required this.records,
    required this.onRetry,
  });

  final PayrollBreakdownKind kind;
  final EmployeeDashboardSummary summary;
  final double dailyRate;
  final bool hidden, loading;
  final String? error;
  final List<AttendanceRecordApi> records;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = kind == PayrollBreakdownKind.overtime
        ? const Color(0xFF10B981)
        : theme.colorScheme.error;
    final formula = breakdownFormula(
      context,
      kind: kind,
      s: summary,
      dailyRate: dailyRate,
      hidden: hidden,
    );
    return SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(breakdownTitle(kind)),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              EmployeePayrollFormulaBanner(formula: formula, tint: tint),
              const SizedBox(height: 12),
              if (loading) const AppContentLoading(rows: 2),
              if (error != null) ...[
                Text(
                  context.tr(error!),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: Text(context.tr('Retry')),
                ),
              ],
              if (!loading && error == null && records.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(context.tr(breakdownEmpty(kind))),
                ),
              if (!loading && records.isNotEmpty)
                Flexible(
                  child: EmployeePayrollBreakdownList(
                    kind: kind,
                    summary: summary,
                    records: records,
                    hidden: hidden,
                    tint: tint,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
