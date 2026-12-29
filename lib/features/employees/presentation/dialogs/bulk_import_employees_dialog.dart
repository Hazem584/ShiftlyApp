import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';
import 'package:shiftly/features/employees/presentation/dialogs/bulk_import_employees_dialog_state.dart';
import 'package:shiftly/features/employees/presentation/widgets/excel_employee_parser.dart';

Future<({String name, List<BulkInviteRow> rows, List<String> issues})?>
pickBulkImportExcel(BuildContext context) async {
  const group = XTypeGroup(label: 'Excel', extensions: ['xlsx']);
  final file = await openFile(acceptedTypeGroups: [group]);
  if (file == null || !context.mounted) return null;
  try {
    if (await file.length() > maxEmployeeImportBytes) {
      if (context.mounted) {
        ToastService.error(
          context,
          message: context.tr('Excel file must be 5 MB or smaller'),
        );
      }
      return null;
    }
    final issues = <String>[];
    return (
      issues: issues,
      name: file.name,
      rows: parseEmployeesExcelBytes(await file.readAsBytes(), issues: issues),
    );
  } catch (_) {
    if (context.mounted) {
      ToastService.error(
        context,
        message: context.tr('Could not read Excel file'),
      );
    }
    return null;
  }
}

Future<bool> showBulkImportEmployeesDialog(
  BuildContext context, {
  required String workspaceId,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (_) => BulkImportEmployeesDialog(workspaceId: workspaceId),
  );
  return res == true;
}

class BulkImportEmployeesDialog extends StatefulWidget {
  const BulkImportEmployeesDialog({super.key, required this.workspaceId});
  final String workspaceId;

  @override
  State<BulkImportEmployeesDialog> createState() =>
      BulkImportEmployeesDialogState();
}

List<Widget> sheetProblems(BuildContext context, List<String> issues) => [
  for (final i in issues.take(30))
    Text(
      context.tr('Row {n} · {reason}', {
        'n': i.split(' · ').first,
        'reason': context.tr(switch (i.split(' · ').last) {
          'title' => 'Invalid job title',
          'salary' => 'Invalid salary',
          'duplicate' => 'Duplicate email',
          _ => 'Invalid email',
        }),
      }),
    ),
];
