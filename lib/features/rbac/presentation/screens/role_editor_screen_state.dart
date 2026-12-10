import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/permission_definition.dart';
import 'package:shiftly/features/rbac/domain/entities/role_permission_entry.dart';
import 'package:shiftly/features/rbac/domain/entities/role_preset.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

import '../widgets/permission_module_card.dart';
import '../widgets/role_access_preview_card.dart';
import '../widgets/role_preset_chips.dart';
import 'role_editor_screen.dart';

class RoleEditorScreenState extends State<RoleEditorScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  late Map<String, RolePermissionEntry> _selected;
  int _level = 3;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final role = widget.existingRole;
    _nameController.text = role?.name ?? '';
    _descController.text = role?.description ?? '';
    _level = role?.hierarchyLevel ?? 3;
    _selected = {for (final p in role?.permissions ?? const []) p.permissionKey: p};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _applyPreset(RolePreset preset) {
    setState(() {
      if (_nameController.text.trim().isEmpty) _nameController.text = preset.name;
      if (_descController.text.trim().isEmpty) _descController.text = preset.description;
      _level = preset.hierarchyLevel;
      _selected = {for (final p in preset.permissions) p.permissionKey: p};
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final repo = getIt<RbacRepository>();
      final list = _selected.values.toList();
      if (widget.existingRole == null) {
        await repo.createRole(widget.workspaceId, name: name, description: _descController.text, hierarchyLevel: _level, permissions: list);
      } else {
        await repo.updateRole(widget.workspaceId, widget.existingRole!.id, name: name, description: _descController.text, hierarchyLevel: _level, permissions: list);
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
    final grouped = <String, List<PermissionDefinition>>{};
    for (final def in widget.catalog.permissions) {
      grouped.putIfAbsent(def.module, () => []).add(def);
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(widget.existingRole == null ? 'Create role' : 'Edit role'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameController, decoration: InputDecoration(labelText: context.tr('Role name'))),
          const SizedBox(height: 12),
          TextField(controller: _descController, decoration: InputDecoration(labelText: context.tr('Description'))),
          const SizedBox(height: 12),
          Row(children: [Text('${context.tr('Hierarchy level')}: L$_level'), Expanded(child: Slider(min: 1, max: 6, divisions: 5, value: _level.toDouble(), onChanged: (v) => setState(() => _level = v.round())))]),
          RolePresetChips(presets: widget.catalog.presets, onSelect: _applyPreset),
          const SizedBox(height: 14),
          RoleAccessPreviewCard(permissions: _selected),
          const SizedBox(height: 14),
          ...grouped.entries.map((e) => PermissionModuleCard(
            moduleName: e.key, definitions: e.value, selected: _selected,
            onToggle: (def, on) => setState(() => on ? _selected[def.key] = RolePermissionEntry(permissionKey: def.key, scope: def.defaultScope) : _selected.remove(def.key)),
            onScopeChanged: (k, s) => setState(() => _selected[k] = _selected[k]!.copyWith(scope: s)),
          )),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _save, child: Text(context.tr(_saving ? 'Saving...' : 'Save role'))),
        ],
      ),
    );
  }
}
