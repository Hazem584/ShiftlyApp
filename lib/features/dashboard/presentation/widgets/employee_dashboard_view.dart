import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_actions.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_attendance_section.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/employee_dashboard_header.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_punctuality_card.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_quick_actions.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_tasks_preview.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_tile.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/salary_expenses/presentation/open_salary_expenses.dart';

class EmployeeDashboardView extends StatelessWidget {
  const EmployeeDashboardView({
    super.key,
    required this.data,
    required this.state,
    this.now,
  });
  final DateTime Function()? now;
  final EmployeeDashboardData data;
  final DashboardLoaded state;

  @override
  Widget build(BuildContext context) => DashboardRefresh(
    onRefresh: () => Future.wait([
      context.read<DashboardCubit>().load(refresh: true),
      context.read<FlexibleAttendanceCubit>().load(refresh: true),
    ]),
    child: ListView(
      key: const Key('employee-dashboard-content'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      children: [
        EmployeeDashboardHeader(data: data, state: state),
        const SizedBox(height: 20),
        EmployeeDashboardAttendanceSection(timezone: data.timezone, now: now),
        const SizedBox(height: 14),
        MotionEntry(
          order: 1,
          child: EmployeeQuickActions(summary: data.summary, dashboard: data),
        ),
        const SizedBox(height: 12),
        MotionEntry(order: 2, child: const DashboardActions.employee()),
        const SizedBox(height: 16),
        EmployeeTasksPreview(timezone: data.timezone),
        const SizedBox(height: 14),
        EmployeeTile(
          key: const Key('employee-my-payroll'),
          icon: Icons.account_balance_wallet_outlined,
          title: context.tr('My salary & earnings'),
          subtitle:
              '${context.tr('Net payable')}: ${data.summary.netPayMonth.toStringAsFixed(2)} ${data.summary.currency}',
          onTap: () => showEmployeeMyPayrollSheet(
            context,
            data.summary,
            dashboard: data,
          ),
        ),
        const SizedBox(height: 12),
        EmployeeTile(
          key: const Key('employee-salary-expenses'),
          icon: Icons.receipt_long_outlined,
          title: context.tr('Salary expenses'),
          subtitle: context.tr('Plan your monthly spending privately'),
          onTap: () => openSalaryExpensesScreen(
            context,
            summary: data.summary,
            dashboard: data,
          ),
        ),
        if (data.summary.totalCheckInsMonth > 0) ...[
          const SizedBox(height: 16),
          EmployeePunctualityCard(summary: data.summary),
        ],
      ],
    ),
  );
}
