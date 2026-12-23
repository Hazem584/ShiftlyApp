import 'package:flutter/material.dart';

import 'workspace_entry_screen_state.dart';

class WorkspaceEntryScreen extends StatefulWidget {
  const WorkspaceEntryScreen({this.join = false, super.key});
  final bool join;
  @override
  State<WorkspaceEntryScreen> createState() => WorkspaceEntryScreenState();
}
