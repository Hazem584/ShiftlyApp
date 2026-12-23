import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_repository.dart';

import 'budget_guard.dart';
import 'budget_preferences.dart';
import 'screens/salary_expenses_screen.dart';

void openSalaryExpensesScreen(
  BuildContext context, {
  required EmployeeDashboardSummary summary,
  EmployeeDashboardData? dashboard,
}) {
  final workspaceId = context
      .read<SessionCoordinator?>()
      ?.state
      .activeMembership
      ?.workspace
      .id;
  if (workspaceId == null || !getIt.isRegistered<SalaryExpensesRepository>()) {
    return;
  }
  final coordinator = context.read<SessionCoordinator>();
  final session = coordinator.state;
  if (!session.isAuthenticated || session.currentUser == null) return;
  final settings = BudgetPreferences(
    'budget.${session.currentUser!.id}.$workspaceId',
    session.activeMembership!.workspace.timezone,
  );
  final now = settings.now;
  final date = dashboard?.date ?? '';
  final year = date.length >= 4
      ? int.tryParse(date.substring(0, 4)) ?? now.year
      : now.year;
  final month = date.length >= 7
      ? int.tryParse(date.substring(5, 7)) ?? now.month
      : now.month;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocBuilder<SessionCoordinator, SessionState>(
        bloc: coordinator,
        builder: (ctx, current) {
          if (current.currentUser?.id != session.currentUser?.id ||
              !current.isAuthenticated ||
              current.activeMembership?.workspace.id != workspaceId) {
            return const SizedBox.shrink();
          }
          return BudgetGuard(
            settings,
            SalaryExpensesScreen(
              settings: settings,
              repository: getIt<SalaryExpensesRepository>(),
              workspaceId: workspaceId,
              year: year,
              month: month,
              netPayable: summary.netPayMonth,
              currency: summary.currency,
            ),
          );
        },
      ),
    ),
  );
}
