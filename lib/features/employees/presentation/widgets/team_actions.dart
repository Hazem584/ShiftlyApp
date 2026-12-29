import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/assign_team_task_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cubit/employees_cubit.dart';

Widget quickActions(BuildContext ctx, Employee e) {
  final ws = ctx.read<EmployeesCubit?>()?.currentScope?.workspaceId;
  return PopupMenuButton<String>(
    tooltip: ctx.tr('Team actions'),
    onSelected: (v) async {
      if (v == 'profile') {
        ctx.push('/employees/${e.id}');
      }
      if (v == 'task' && ws != null) {
        await showAssignTeamTaskDialog(ctx, workspaceId: ws, initial: [e]);
      }
      if (v == 'share') {
        try {
          final uri = e.phone?.isNotEmpty == true
              ? Uri(scheme: 'sms', path: e.phone)
              : Uri(scheme: 'mailto', path: e.email);
          if (!await launchUrl(uri)) {
            throw StateError('unavailable');
          }
        } catch (_) {
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text(ctx.tr('Messaging unavailable'))),
            );
          }
        }
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(value: 'profile', child: Text(ctx.tr('Overview'))),
      if (ws != null &&
          getIt.isRegistered<TeamWorkRepository>() &&
          e.employmentStatus == EmploymentStatus.active)
        PopupMenuItem(value: 'task', child: Text(ctx.tr('Assign task'))),
      if (e.phone?.isNotEmpty == true || e.email?.isNotEmpty == true)
        PopupMenuItem(value: 'share', child: Text(ctx.tr('Message employee'))),
    ],
  );
}
