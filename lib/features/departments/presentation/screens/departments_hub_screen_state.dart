import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';

import '../widgets/department_card.dart';
import '../widgets/industry_template_sheet.dart';
import 'department_details_screen.dart';
import 'department_editor_screen.dart';
import 'departments_hub_screen.dart';

class DepartmentsHubScreenState extends State<DepartmentsHubScreen> {
  List<DepartmentItem> _departments = const [];
  bool _loading = true;
  String? _error;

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
    setState(() => (_loading = true, _error = null));
    try {
      final list = await getIt<DepartmentsRepository>().listDepartments(widget.workspaceId);
      if (mounted) setState(() => (_departments = list, _loading = false));
    } catch (error) {
      if (mounted) setState(() => (_loading = false, _error = ApiErrorParser.parse(error).message));
    }
  }

  Future<void> _openTemplates() async {
    if (!getIt.isRegistered<DepartmentsRepository>()) return;
    final templates = await getIt<DepartmentsRepository>().listTemplates(widget.workspaceId);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => IndustryTemplateSheet(
        templates: templates,
        onSelect: (t) async {
          Navigator.of(ctx).pop();
          setState(() => _loading = true);
          try {
            final updated = await getIt<DepartmentsRepository>().applyTemplate(widget.workspaceId, t.key);
            if (mounted) setState(() => (_departments = updated, _loading = false));
          } catch (error) {
            if (mounted) setState(() => (_loading = false, _error = ApiErrorParser.parse(error).message));
          }
        },
      ),
    );
  }

  Future<void> _openEditor() async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => DepartmentEditorScreen(workspaceId: widget.workspaceId, allDepartments: _departments)));
    if (saved == true) _load();
  }

  Future<void> _openDetails(DepartmentItem dept) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => DepartmentDetailsScreen(workspaceId: widget.workspaceId, departmentId: dept.id, allDepartments: _departments)));
    if (changed == true) _load();
  }

  List<({DepartmentItem item, bool isChild})> _ordered() {
    final roots = _departments.where((d) => d.parentId == null).toList();
    final out = <({DepartmentItem item, bool isChild})>[];
    for (final root in roots) {
      out.add((item: root, isChild: false));
      for (final child in _departments.where((d) => d.parentId == root.id)) {
        out.add((item: child, isChild: true));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final ordered = _ordered();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Departments')), actions: [IconButton(icon: const Icon(Icons.auto_awesome), tooltip: context.tr('Choose industry template'), onPressed: _openTemplates)]),
      floatingActionButton: FloatingActionButton.extended(onPressed: _openEditor, icon: const Icon(Icons.add), label: Text(context.tr('Create department'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), const SizedBox(height: 12), FilledButton(onPressed: _load, child: Text(context.tr('Retry')))]))
          : ordered.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(context.tr('No departments yet')), const SizedBox(height: 12), FilledButton.icon(onPressed: _openTemplates, icon: const Icon(Icons.auto_awesome), label: Text(context.tr('Apply industry template')))]))
          : RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(16), children: ordered.map((e) => DepartmentCard(department: e.item, isSubDepartment: e.isChild, onTap: () => _openDetails(e.item))).toList())),
    );
  }
}
