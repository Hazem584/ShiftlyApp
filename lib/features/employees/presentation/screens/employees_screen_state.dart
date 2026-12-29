import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_footer_bar.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen_heading.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_search_bar.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_team_summary_bar.dart';

import '../widgets/search_shortcut.dart';
import 'team_body.dart';

class EmployeesScreenState extends State<EmployeesScreen> {
  final focus = FocusNode();
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    context.read<EmployeesCubit>().ensureLoaded();
  }

  @override
  Widget build(BuildContext context) => searchShortcut(
    context,
    focus,
    Scaffold(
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
                      status: loaded.status == EmployeeStatusFilter.active
                          ? loaded.status
                          : null,
                      attendanceFilter: f,
                      refresh: true,
                    ),
                  ),
                EmployeeSearchBar(
                  focus: focus,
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
                    status: loaded?.status == EmployeeStatusFilter.active
                        ? loaded?.status
                        : null,
                    attendanceFilter: f,
                    refresh: loaded != null,
                  ),
                  onStatusChanged: (st) => cubit.load(
                    query: query,
                    status: st,
                    attendanceFilter: st == EmployeeStatusFilter.active
                        ? loaded?.attendanceFilter
                        : null,
                    refresh: loaded != null,
                  ),
                ),
                Expanded(
                  child: teamBody(context, s, () => openAddEmployee(context)),
                ),
                EmployeesFooterBar(onInvite: () => openAddEmployee(context)),
              ],
            );
          },
        ),
      ),
    ),
  );
}
