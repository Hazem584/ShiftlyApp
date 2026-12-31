import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

import '../cubit/team_month_cubit.dart';
import 'month_activity.dart';
import 'team_calendar.dart';
import 'write_note.dart';

class TeamMonthPage extends StatelessWidget {
  const TeamMonthPage(this.activity, {super.key});
  final bool activity;
  @override
  Widget build(BuildContext context) =>
      !getIt.isRegistered<TeamTools>() ||
          !getIt.isRegistered<AttendanceCalendarRepository>()
      ? Center(child: Text(context.tr('No activity this month')))
      : BlocBuilder<TeamMonthCubit, MonthView>(
          builder: (ctx, s) {
            final c = ctx.read<TeamMonthCubit>();
            final m = s.month;
            return DashboardRefresh(
              onRefresh: () async {
                if (!s.busy) await c.load();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: ctx.tr('Previous month'),
                        onPressed: s.busy ? null : () => c.load(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          MaterialLocalizations.of(ctx).formatMonthYear(m),
                          textAlign: TextAlign.center,
                          style: Theme.of(ctx).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: ctx.tr('Next month'),
                        onPressed: s.busy ? null : () => c.load(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  if (s.busy) const LinearProgressIndicator(),
                  if (s.failed)
                    OutlinedButton(
                      onPressed: () => c.load(),
                      child: Text(ctx.tr('Retry')),
                    ),
                  if (s.info != null)
                    MotionEntry(
                      key: ValueKey(m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          if (activity) ...[
                            const WriteNote(),
                            ...monthActivity(ctx, s, c.timezone),
                          ] else
                            ...teamCalendar(ctx, s),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
}
