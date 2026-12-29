import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/dialogs/bulk_import_employees_dialog.dart';

import '../../domain/repositories/team_tools.dart';
import 'team_directory.dart';

class EmployeesScreenHeading extends StatelessWidget {
  const EmployeesScreenHeading({required this.total, super.key});
  final int? total;

  @override
  Widget build(BuildContext context) {
    final wsId = context
        .watch<SessionCoordinator?>()
        ?.state
        .activeMembership
        ?.workspace
        .id;
    final cubit = context.read<EmployeesCubit>();
    final scope = cubit.currentScope;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Your team'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  total != null
                      ? context.tr('{count} people', {'count': '$total'})
                      : context.tr('Manage your workspace team'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (scope != null &&
              scope.canManage &&
              getIt.isRegistered<TeamTools>())
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: context.tr('Team tools'),
              onPressed: () {
                final s = cubit.state;
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => TeamDirectory(
                      cubit,
                      scope,
                      s is EmployeesLoaded ? s.query : '',
                    ),
                  ),
                );
              },
            ),
          if (wsId != null)
            IconButton(
              tooltip: context.tr('Import employees from Excel'),
              icon: const Icon(Icons.upload_file_rounded),
              onPressed: () async {
                final ok = await showBulkImportEmployeesDialog(
                  context,
                  workspaceId: wsId,
                );
                if (ok && context.mounted) {
                  context.read<EmployeesCubit>().load(refresh: true);
                }
              },
            ),
        ],
      ),
    );
  }
}
