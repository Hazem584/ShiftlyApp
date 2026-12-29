import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_list.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_pending_invitations.dart';

class EmployeesLoadedBody extends StatelessWidget {
  const EmployeesLoadedBody({
    required this.state,
    required this.onInvite,
    super.key,
  });

  final EmployeesLoaded state;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmployeesCubit>();
    final hasFilters =
        state.query.isNotEmpty ||
        state.status != null ||
        state.attendanceFilter != null;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: RefreshProgressBar(visible: state.refreshing),
        ),
        if (state.pendingInvitations.isNotEmpty)
          EmployeePendingInvitations(invitations: state.pendingInvitations),
        if (state.failure != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              state.failure!.message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Expanded(
          child: MotionEntry(
            key: ValueKey((state.query, state.status, state.attendanceFilter)),
            child: state.employees.isEmpty
                ? EmptyState(
                    icon: !hasFilters
                        ? Icons.group_add_outlined
                        : Icons.person_search_outlined,
                    title: !hasFilters
                        ? 'No employees yet'
                        : 'No matching employees',
                    message: !hasFilters
                        ? 'Invite your first team member to get started.'
                        : 'Try another name or clear your search.',
                    action: !hasFilters
                        ? FilledButton.icon(
                            onPressed: onInvite,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(context.tr('Invite employee')),
                          )
                        : OutlinedButton.icon(
                            onPressed: () => cubit.load(refresh: true),
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: Text(context.tr('Clear filters')),
                          ),
                  )
                : EmployeeList(
                    employees: state.employees,
                    hasMore: state.hasMore,
                    loadingMore: state.loadingMore,
                    onLoadMore: cubit.loadMore,
                    onRefresh: () => cubit.load(
                      query: state.query,
                      status: state.status,
                      attendanceFilter: state.attendanceFilter,
                      refresh: true,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
