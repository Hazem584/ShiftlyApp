import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';

import '../widgets/assign_department_member_dialog.dart';
import 'department_details_screen.dart';
import 'department_editor_screen.dart';

class DepartmentDetailsScreenState extends State<DepartmentDetailsScreen> {
  DepartmentItem? _dept;
  bool _loading = true;
  bool _changed = false;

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
      final res = await getIt<DepartmentsRepository>().getDepartment(widget.workspaceId, widget.departmentId);
      if (mounted) setState(() => (_dept = res, _loading = false));
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assignMember() async {
    final added = await showDialog<bool>(context: context, builder: (_) => AssignDepartmentMemberDialog(workspaceId: widget.workspaceId, fixedDepartmentId: widget.departmentId));
    if (added == true) { _changed = true; _load(); }
  }

  Future<void> _removeMember(String memberId) async {
    await getIt<DepartmentsRepository>().removeMember(widget.workspaceId, widget.departmentId, memberId);
    _changed = true;
    _load();
  }

  Future<void> _edit() async {
    if (_dept == null) return;
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => DepartmentEditorScreen(workspaceId: widget.workspaceId, allDepartments: widget.allDepartments, existing: _dept)));
    if (saved == true) { _changed = true; _load(); }
  }

  Future<void> _syncChat() async {
    if (_dept == null || !getIt.isRegistered<DepartmentsRepository>()) return;
    try {
      final name = await getIt<DepartmentsRepository>().syncChatChannel(widget.workspaceId, widget.departmentId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${context.tr('Department chat synced')}: $name')));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final dept = _dept;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) Navigator.of(context).pop(_changed); },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text(dept?.name ?? context.tr('Department')),
            actions: [
              if (dept != null) IconButton(icon: const Icon(Icons.forum_outlined), tooltip: context.tr('Sync department chat'), onPressed: _syncChat),
              if (dept != null) IconButton(icon: const Icon(Icons.edit_outlined), onPressed: _edit),
            ],
            bottom: TabBar(tabs: [Tab(text: context.tr('Team')), Tab(text: context.tr('Rules & capabilities'))]),
          ),
          floatingActionButton: FloatingActionButton.extended(onPressed: _assignMember, icon: const Icon(Icons.person_add_alt_1), label: Text(context.tr('Add member'))),
          body: _loading || dept == null
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(children: [
                  ListView(padding: const EdgeInsets.all(16), children: dept.members.isEmpty ? [Center(child: Text(context.tr('No members in this department')))] : dept.members.map((m) => Card(child: ListTile(title: Text(m.memberName), subtitle: Text('${m.roleName ?? context.tr('No role')}${m.isPrimary ? ' · ${context.tr('Primary')}' : ''}'), trailing: IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _removeMember(m.memberId))))).toList()),
                  ListView(padding: const EdgeInsets.all(16), children: [ListTile(title: Text(context.tr('Inherit workspace rules')), subtitle: Text(dept.inheritWorkspaceRules ? context.tr('Enabled') : context.tr('Custom rules'))), ListTile(title: Text(context.tr('Restrict by department capabilities')), subtitle: Text(dept.restrictByCapabilities ? '${dept.capabilities.length} ${context.tr('permissions')}' : context.tr('All role features')))]),
                ]),
        ),
      ),
    );
  }
}
