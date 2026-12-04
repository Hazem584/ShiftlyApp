import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';

class DepartmentCardChips extends StatelessWidget {
  const DepartmentCardChips({required this.department, super.key});
  final DepartmentModel department;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (department.leaderName != null)
          ActionChip(
            avatar: const Icon(Icons.person_outline, size: 16),
            label: Text('${context.tr('Leader')}: ${department.leaderName}'),
            onPressed: null,
          ),
        if (department.joinCode != null)
          ActionChip(
            avatar: const Icon(Icons.qr_code_2_outlined, size: 16),
            label: Text('${context.tr('Join code')}: ${department.joinCode}'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: department.joinCode!));
              ToastService.info(context, message: 'Department join code copied.');
            },
          ),
      ],
    );
  }
}
