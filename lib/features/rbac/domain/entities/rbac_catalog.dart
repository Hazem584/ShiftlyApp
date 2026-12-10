import 'permission_definition.dart';
import 'role_preset.dart';

class RbacCatalog {
  const RbacCatalog({required this.permissions, required this.presets});

  final List<PermissionDefinition> permissions;
  final List<RolePreset> presets;

  factory RbacCatalog.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] as List<Object?>? ?? const [];
    final rawPresets = json['presets'] as List<Object?>? ?? const [];
    return RbacCatalog(
      permissions: rawPerms
          .whereType<Map<String, dynamic>>()
          .map(PermissionDefinition.fromJson)
          .toList(),
      presets: rawPresets
          .whereType<Map<String, dynamic>>()
          .map(RolePreset.fromJson)
          .toList(),
    );
  }
}
