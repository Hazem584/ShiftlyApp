import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_member_assignment.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';

import 'assign_department_member_dialog.dart';
import 'employee_departments_section.dart';

class EmployeeDepartmentsSectionState extends State<EmployeeDepartmentsSection> {
  List<DepartmentMemberAssignment> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<DepartmentsRepository>()) {
      setState(() => _loading = false);
      return;
    }
    try {
      final list = await getIt<DepartmentsRepository>()
          .listMemberDepartments(widget.workspaceId, widget.membershipId);
      if (mounted) setState(() => (_items = list, _loading = false));
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assign() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AssignDepartmentMemberDialog(
        workspaceId: widget.workspaceId,
        fixedMemberId: widget.membershipId,
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _remove(DepartmentMemberAssignment item) async {
    await getIt<DepartmentsRepository>().removeMember(
      widget.workspaceId,
      item.departmentId,
      widget.membershipId,
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(context.tr('Departments & roles'), style: Theme.of(context).textTheme.titleMedium)),
              TextButton.icon(onPressed: _assign, icon: const Icon(Icons.add, size: 18), label: Text(context.tr('Assign'))),
            ]),
            if (_loading)
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator())
            else if (_items.isEmpty)
              Text(context.tr('No departments assigned yet'))
            else
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _items.map((item) => InputChip(
                  label: Text('${item.departmentName}${item.roleName != null ? ' · ${item.roleName}' : ''}${item.isPrimary ? ' ★' : ''}'),
                  onDeleted: () => _remove(item),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
