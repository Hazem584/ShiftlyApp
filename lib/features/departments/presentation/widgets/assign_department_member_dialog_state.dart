import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

import 'assign_department_member_dialog.dart';

class AssignDepartmentMemberDialogState extends State<AssignDepartmentMemberDialog> {
  List<DepartmentItem> _departments = const [];
  List<Employee> _employees = const [];
  List<CustomRole> _roles = const [];
  String? _departmentId;
  String? _memberId;
  String? _roleId;
  bool _isPrimary = false;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _departmentId = widget.fixedDepartmentId;
    _memberId = widget.fixedMemberId;
    _load();
  }

  Future<void> _load() async {
    try {
      final deptsF = widget.fixedDepartmentId == null && getIt.isRegistered<DepartmentsRepository>()
          ? getIt<DepartmentsRepository>().listDepartments(widget.workspaceId)
          : Future.value(<DepartmentItem>[]);
      final empF = widget.fixedMemberId == null && getIt.isRegistered<EmployeeRepository>()
          ? getIt<EmployeeRepository>().listEmployees(workspaceId: widget.workspaceId, limit: 100).then((p) => p.data)
          : Future.value(<Employee>[]);
      final rolesF = getIt.isRegistered<RbacRepository>()
          ? getIt<RbacRepository>().listRoles(widget.workspaceId)
          : Future.value(<CustomRole>[]);
      final res = await Future.wait([deptsF, empF, rolesF]);
      if (!mounted) return;
      setState(() {
        _departments = res[0] as List<DepartmentItem>;
        _employees = res[1] as List<Employee>;
        _roles = res[2] as List<CustomRole>;
        _departmentId ??= _departments.isNotEmpty ? _departments.first.id : null;
        _memberId ??= _employees.isNotEmpty ? _employees.first.id : null;
        _roleId ??= _roles.isNotEmpty ? _roles.first.id : null;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_departmentId == null || _memberId == null || _saving) return;
    setState(() => _saving = true);
    try {
      await getIt<DepartmentsRepository>().assignMember(widget.workspaceId, _departmentId!, memberId: _memberId!, roleId: _roleId, isPrimary: _isPrimary);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Assign to department')),
      content: _loading
          ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
          : Column(mainAxisSize: MainAxisSize.min, children: [
              if (widget.fixedDepartmentId == null)
                DropdownButtonFormField<String>(initialValue: _departmentId, decoration: InputDecoration(labelText: context.tr('Department')), items: _departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(), onChanged: (v) => setState(() => _departmentId = v)),
              if (widget.fixedMemberId == null)
                DropdownButtonFormField<String>(initialValue: _memberId, decoration: InputDecoration(labelText: context.tr('Employee')), items: _employees.map((e) => DropdownMenuItem(value: e.id, child: Text(e.fullName ?? e.email ?? e.id))).toList(), onChanged: (v) => setState(() => _memberId = v)),
              DropdownButtonFormField<String?>(initialValue: _roleId, decoration: InputDecoration(labelText: context.tr('Role in department')), items: [DropdownMenuItem<String?>(value: null, child: Text(context.tr('No role'))), ..._roles.map((r) => DropdownMenuItem<String?>(value: r.id, child: Text(r.name)))], onChanged: (v) => setState(() => _roleId = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr('Primary department')), value: _isPrimary, onChanged: (v) => setState(() => _isPrimary = v)),
            ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(context.tr('Cancel'))),
        FilledButton(onPressed: _saving || _loading ? null : _save, child: Text(context.tr('Save'))),
      ],
    );
  }
}
