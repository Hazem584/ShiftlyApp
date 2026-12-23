import 'package:flutter/material.dart';

import 'workspace_join_by_code_screen_state.dart';

class WorkspaceJoinByCodeScreen extends StatefulWidget {
  const WorkspaceJoinByCodeScreen({this.initialCode, super.key});

  final String? initialCode;

  @override
  State<WorkspaceJoinByCodeScreen> createState() =>
      WorkspaceJoinByCodeScreenState();
}
