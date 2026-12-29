import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';

import 'task_form_state.dart';

Future<bool> showAssignTeamTaskDialog(
  BuildContext context, {
  required String workspaceId,
  List<Employee> initial = const [],
}) async =>
    (await showDialog<bool>(
      context: context,
      builder: (_) => TeamTaskForm(workspaceId, initial),
    )) ??
    false;

class TeamTaskForm extends StatefulWidget {
  const TeamTaskForm(this.workspaceId, this.initial, {super.key});
  final String workspaceId;
  final List<Employee> initial;
  @override
  State<TeamTaskForm> createState() => TaskFormState();
}
