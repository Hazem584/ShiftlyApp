import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

import 'manager_copilot_sheet_state.dart';

class ManagerCopilotSheet extends StatefulWidget {
  const ManagerCopilotSheet({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  State<ManagerCopilotSheet> createState() => ManagerCopilotSheetState();
}

Future<void> showManagerCopilotSheet(BuildContext context, String workspaceId) {
  final repo = context.read<DashboardRepository>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => RepositoryProvider<DashboardRepository>.value(
      value: repo,
      child: ManagerCopilotSheet(workspaceId: workspaceId),
    ),
  );
}
