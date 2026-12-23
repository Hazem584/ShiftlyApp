import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_footer_bar.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_loaded_body.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen_heading.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_search_bar.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_team_summary_bar.dart';
import 'package:shiftly/features/employees/presentation/widgets/employees_loading.dart';

class EmployeesScreenState extends State<EmployeesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EmployeesCubit>().ensureLoaded();
  }

  Future<void> _openAddEmployee(BuildContext context) async {
    final added = await context.push<bool>('/employees/add');
    if (added == true && context.mounted) {
      ToastService.success(context, message: 'Invitation created successfully');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: BlocBuilder<EmployeesCubit, EmployeesState>(
        builder: (context, s) {
          final cubit = context.read<EmployeesCubit>();
          final loaded = s is EmployeesLoaded ? s : null;
          final query = loaded?.query ?? '';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmployeesScreenHeading(total: loaded?.total),
              if (loaded != null)
                EmployeeTeamSummaryBar(
                  summary: loaded.summary,
                  selected: loaded.attendanceFilter,
                  onSelected: (f) => cubit.load(
                    query: query,
                    attendanceFilter: f,
                    refresh: true,
                  ),
                ),
              EmployeeSearchBar(
                initialQuery: query,
                attendanceFilter: loaded?.attendanceFilter,
                status: loaded?.status,
                onChanged: (q) => cubit.load(
                  query: q,
                  status: loaded?.status,
                  attendanceFilter: loaded?.attendanceFilter,
                  refresh: loaded != null,
                ),
                onAttendanceChanged: (f) => cubit.load(
                  query: query,
                  attendanceFilter: f,
                  refresh: loaded != null,
                ),
                onStatusChanged: (st) => cubit.load(
                  query: query,
                  status: st,
                  refresh: loaded != null,
                ),
              ),
              Expanded(child: _stateBody(context, s)),
              EmployeesFooterBar(onInvite: () => _openAddEmployee(context)),
            ],
          );
        },
      ),
    ),
  );

  Widget _stateBody(BuildContext context, EmployeesState state) =>
      switch (state) {
        EmployeesLoading() => const EmployeesLoadingView(),
        EmployeesError(:final message) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: context.tr('Could not load employees'),
          message: message,
          action: FilledButton(
            onPressed: context.read<EmployeesCubit>().load,
            child: Text(context.tr('Retry')),
          ),
        ),
        EmployeesLoaded() => EmployeesLoadedBody(
          state: state,
          onInvite: () => _openAddEmployee(context),
        ),
        _ => const SizedBox.shrink(),
      };
}
