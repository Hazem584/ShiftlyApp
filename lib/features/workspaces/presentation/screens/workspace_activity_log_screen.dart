import 'package:flutter/material.dart';

import 'workspace_activity_log_screen_state.dart';

class WorkspaceActivityLogScreen extends StatefulWidget {
  const WorkspaceActivityLogScreen({required this.workspaceId, super.key});
  final String workspaceId;

  @override
  State<WorkspaceActivityLogScreen> createState() =>
      WorkspaceActivityLogScreenState();
}
