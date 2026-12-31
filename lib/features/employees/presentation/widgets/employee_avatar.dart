import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';

Widget employeeAvatar(BuildContext context, Employee employee) {
  final colors = Theme.of(context).colorScheme;
  return Hero(
    tag: 'employee-avatar-${employee.id}',
    child: CircleAvatar(
      radius: 22,
      foregroundImage: employee.avatarUrl?.isNotEmpty == true
          ? NetworkImage(employee.avatarUrl!)
          : null,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      child: Text(employee.initials),
    ),
  );
}
