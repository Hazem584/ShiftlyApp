import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';

class DepartmentCard extends StatelessWidget {
  const DepartmentCard({
    required this.department,
    required this.isSubDepartment,
    required this.onTap,
    super.key,
  });

  final DepartmentItem department;
  final bool isSubDepartment;
  final VoidCallback onTap;

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value == null ? const Color(0xFF6C5CE7) : Color(value);
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(department.color);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isSubDepartment ? 24 : 0,
        bottom: 10,
      ),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.16),
            child: Icon(
              isSubDepartment ? Icons.subdirectory_arrow_right : Icons.apartment_rounded,
              color: color,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  department.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (department.code != null && department.code!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    department.code!,
                    style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          subtitle: Text(
            '${department.memberCount} ${context.tr('employees')} · '
            '${department.restrictByCapabilities ? context.tr('Restricted capabilities') : context.tr('All role features')}',
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
