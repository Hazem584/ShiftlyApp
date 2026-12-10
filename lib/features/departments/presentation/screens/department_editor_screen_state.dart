import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_capability.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';
import 'package:shiftly/features/rbac/domain/entities/permission_definition.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

import 'department_editor_screen.dart';

class DepartmentEditorScreenState extends State<DepartmentEditorScreen> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _desc = TextEditingController();
  String? _parentId;
  bool _restrict = false;
  bool _inheritRules = true;
  bool _saving = false;
  List<PermissionDefinition> _catalog = const [];
  final Map<String, String> _caps = {};

  @override
  void initState() {
    super.initState();
    final d = widget.existing;
    _name.text = d?.name ?? '';
    _code.text = d?.code ?? '';
    _desc.text = d?.description ?? '';
    _parentId = d?.parentId;
    _restrict = d?.restrictByCapabilities ?? false;
    _inheritRules = d?.inheritWorkspaceRules ?? true;
    for (final c in d?.capabilities ?? const <DepartmentCapability>[]) {
      _caps[c.permissionKey] = c.maxScope;
    }
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    if (!getIt.isRegistered<RbacRepository>()) return;
    try {
      final cat = await getIt<RbacRepository>().getCatalog(widget.workspaceId);
      if (mounted) setState(() => _catalog = cat.permissions);
    } catch (_) {}
  }

  @override
  void dispose() {
    _name.dispose(); _code.dispose(); _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final repo = getIt<DepartmentsRepository>();
      final caps = _caps.entries.map((e) => DepartmentCapability(permissionKey: e.key, maxScope: e.value)).toList();
      if (widget.existing == null) {
        await repo.createDepartment(widget.workspaceId, name: _name.text, code: _code.text, description: _desc.text, parentId: _parentId, restrictByCapabilities: _restrict, inheritWorkspaceRules: _inheritRules, capabilities: caps);
      } else {
        await repo.updateDepartment(widget.workspaceId, widget.existing!.id, name: _name.text, code: _code.text, description: _desc.text, parentId: _parentId, restrictByCapabilities: _restrict, inheritWorkspaceRules: _inheritRules, capabilities: caps);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiErrorParser.parse(error).message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final parents = widget.allDepartments.where((d) => d.id != widget.existing?.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(widget.existing == null ? 'Create department' : 'Edit department'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: context.tr('Department name'))),
          const SizedBox(height: 12),
          TextField(controller: _code, decoration: InputDecoration(labelText: context.tr('Department code'))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _parentId,
            decoration: InputDecoration(labelText: context.tr('Parent department')),
            items: [DropdownMenuItem<String?>(value: null, child: Text(context.tr('Top level'))), ...parents.map((p) => DropdownMenuItem<String?>(value: p.id, child: Text(p.name)))],
            onChanged: (v) => setState(() => _parentId = v),
          ),
          SwitchListTile(title: Text(context.tr('Inherit workspace rules')), value: _inheritRules, onChanged: (v) => setState(() => _inheritRules = v)),
          SwitchListTile(title: Text(context.tr('Restrict by department capabilities')), value: _restrict, onChanged: (v) => setState(() => _restrict = v)),
          if (_restrict) ..._catalog.map((def) => CheckboxListTile(value: _caps.containsKey(def.key), title: Text(context.tr(def.label)), subtitle: Text(context.tr(def.module)), onChanged: (on) => setState(() => on == true ? _caps[def.key] = def.defaultScope : _caps.remove(def.key)))),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _save, child: Text(context.tr(_saving ? 'Saving...' : 'Save department'))),
        ],
      ),
    );
  }
}
