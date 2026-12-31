import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/features/attendance/presentation/cubit/employee_attendance_cubit.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_record_card.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_attendance_history_header.dart';
import 'history_correction_action.dart';

class EmployeeAttendanceHistory extends StatelessWidget {
  const EmployeeAttendanceHistory({
    super.key,
    required this.timezone,
    this.includeControls = true,
  });
  final String timezone;
  final bool includeControls;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EmployeeAttendanceCubit, EmployeeAttendanceState>(
        builder: (context, state) {
          final wide =
              MediaQuery.sizeOf(context).width >= 680 &&
              MediaQuery.textScalerOf(context).scale(14) < 20;
          final showCards =
              !state.initialLoading && state.records.isNotEmpty && !wide;
          return DashboardRefresh(
            onRefresh: () => Future.wait([
              context.read<EmployeeAttendanceCubit>().load(refresh: true),
              if (includeControls)
                context.read<FlexibleAttendanceCubit>().load(refresh: true),
            ]),
            child: CustomScrollView(
              key: const Key('employee-attendance-list'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildEmployeeAttendanceHistoryHeader(
                      context: context,
                      state: state,
                      timezone: timezone,
                      includeControls: includeControls,
                      wide: wide,
                    ),
                  ),
                ),
                if (showCards)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    sliver: SliverList.builder(
                      itemCount: state.records.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AttendanceRecordCard(
                          record: state.records[index],
                          timezone: timezone,
                          trailing: historyCorrectionAction(
                            context,
                            state.records[index],
                            timezone,
                          ),
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  sliver: SliverToBoxAdapter(
                    child: state.hasMore
                        ? OutlinedButton(
                            onPressed: state.loadingMore
                                ? null
                                : context
                                      .read<EmployeeAttendanceCubit>()
                                      .loadMore,
                            child: state.loadingMore
                                ? const SizedBox.square(
                                    dimension: 20,
                                    child: BusyIndicator(),
                                  )
                                : Text(context.tr('Load more')),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
