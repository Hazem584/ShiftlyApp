import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/permission_definition.dart';
import 'package:shiftly/features/rbac/domain/entities/role_permission_entry.dart';

class PermissionModuleCard extends StatelessWidget {
  const PermissionModuleCard({
    required this.moduleName,
    required this.definitions,
    required this.selected,
    required this.onToggle,
    required this.onScopeChanged,
    super.key,
  });

  final String moduleName;
  final List<PermissionDefinition> definitions;
  final Map<String, RolePermissionEntry> selected;
  final void Function(PermissionDefinition def, bool enabled) onToggle;
  final void Function(String key, String scope) onScopeChanged;

  String _scopeLabel(BuildContext context, String scope) {
    return switch (scope) {
      'SELF' => context.tr('Self only'),
      'WORKSPACE' => context.tr('All company'),
      _ => context.tr('Department'),
    };
  }

  String _nextScope(PermissionDefinition def, String current) {
    if (!def.supportsDepartmentScope) return 'WORKSPACE';
    return switch (current) {
      'SELF' => 'DEPARTMENT',
      'DEPARTMENT' => 'WORKSPACE',
      _ => 'SELF',
    };
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = definitions.where((d) => selected.containsKey(d.key)).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text(
          '${context.tr(moduleName)} ($activeCount/${definitions.length})',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: definitions.map((def) {
          final entry = selected[def.key];
          final enabled = entry != null;
          return ListTile(
            title: Text(context.tr(def.label)),
            subtitle: Text(context.tr(def.description)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (enabled)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ActionChip(
                      label: Text(_scopeLabel(context, entry.scope)),
                      onPressed: () =>
                          onScopeChanged(def.key, _nextScope(def, entry.scope)),
                    ),
                  ),
                Switch(
                  value: enabled,
                  onChanged: (v) => onToggle(def, v),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
