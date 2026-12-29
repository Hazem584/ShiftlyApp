import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';

import '../../domain/team_month.dart';

Future<void> compareTeam(
  BuildContext ctx,
  String ws,
  List<Employee> people,
) async {
  final zone =
      ctx
          .read<SessionCoordinator?>()
          ?.state
          .activeMembership
          ?.workspace
          .timezone ??
      'Africa/Cairo';
  final now = WorkspaceTime.inWorkspace(DateTime.now().toUtc(), zone);
  final month = getIt<AttendanceCalendarRepository>().loadMonth(
    workspaceId: ws,
    timezone: zone,
    year: now.year,
    month: now.month,
  );
  await showModalBottomSheet<void>(
    context: ctx,
    showDragHandle: true,
    builder: (d) => FutureBuilder(
      future: month,
      builder: (c, s) {
        if (s.hasError) {
          return TextButton(
            onPressed: () {
              Navigator.pop(d);
              compareTeam(ctx, ws, people);
            },
            child: Text(d.tr('Retry')),
          );
        }
        if (!s.hasData) return const LinearProgressIndicator();
        return ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(d.tr('Compare attendance')),
              subtitle: Text(MaterialLocalizations.of(d).formatMonthYear(now)),
            ),
            for (final e in people)
              Builder(
                builder: (_) {
                  final stats = teamMonth(s.data!, e.id);
                  return ListTile(
                    title: Text(e.displayName),
                    subtitle: Text(
                      d.tr('Present {p} · Late {l} · Absent {a}', {
                        'p': '${stats.attended}',
                        'l': '${stats.late}',
                        'a': '${stats.absent}',
                      }),
                    ),
                    trailing: Text(
                      rateText(stats.attended, stats.attended + stats.absent),
                    ),
                  );
                },
              ),
          ],
        );
      },
    ),
  );
}
