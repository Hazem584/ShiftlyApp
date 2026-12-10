import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';

class RoleListCard extends StatelessWidget {
  const RoleListCard({
    required this.role,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final CustomRole role;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value == null ? const Color(0xFF6C5CE7) : Color(value);
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(role.color);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.16),
          child: Text(
            'L${role.hierarchyLevel}',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          role.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${role.permissions.length} ${context.tr('permissions')} · '
          '${role.memberCount} ${context.tr('members')}'
          '${role.description != null && role.description!.isNotEmpty ? '\n${role.description}' : ''}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: context.tr('Delete'),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
