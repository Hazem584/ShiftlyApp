import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'assign_team_task_dialog.dart';
import 'task_people.dart';

class TaskFormState extends State<TeamTaskForm> {
  final _title = TextEditingController();
  late final _selected = widget.initial.map((e) => e.id).toSet();
  String _priority = 'MEDIUM';
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || _title.text.trim().isEmpty || _selected.isEmpty) return;
    setState(() => _saving = true);
    try {
      await getIt<TeamWorkRepository>().createAssignedTask(
        widget.workspaceId,
        assigneeMembershipIds: _selected.toList(),
        title: _title.text.trim(),
        priority: _priority,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ToastService.error(context, message: 'Could not assign task.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Assign task to team')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            onChanged: (_) => setState(() {}),
            maxLength: 200,
            enabled: !_saving,
            decoration: InputDecoration(labelText: context.tr('Task title')),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _priority,
            decoration: InputDecoration(labelText: context.tr('Priority')),
            items: [
              for (final p in const ['LOW', 'MEDIUM', 'HIGH'])
                DropdownMenuItem(value: p, child: Text(context.tr(p))),
            ],
            onChanged: _saving
                ? null
                : (v) => setState(() => _priority = v ?? 'MEDIUM'),
          ),
          const SizedBox(height: 12),
          Text(context.tr('Select employees')),
          TaskPeople(
            widget.workspaceId,
            widget.initial,
            _selected,
            _saving,
            () => setState(() {}),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: _saving || _title.text.trim().isEmpty || _selected.isEmpty
            ? null
            : _submit,
        child: Text(context.tr('Assign')),
      ),
    ],
  );
}
