import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';

class RolePermissionsSwitchesCard extends StatelessWidget {
  const RolePermissionsSwitchesCard({
    required this.permissions,
    required this.onToggle,
    super.key,
  });

  final Map<String, bool> permissions;
  final void Function(String key, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < kWorkspacePermissionMeta.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            SwitchListTile(
              title: Text(context.tr(kWorkspacePermissionMeta[i].title)),
              subtitle: Text(context.tr(kWorkspacePermissionMeta[i].subtitle)),
              value: permissions[kWorkspacePermissionMeta[i].key] ?? false,
              onChanged: (val) => onToggle(kWorkspacePermissionMeta[i].key, val),
            ),
          ],
        ],
      ),
    );
  }
}
