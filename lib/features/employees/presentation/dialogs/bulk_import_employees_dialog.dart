import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';
import 'package:shiftly/features/employees/presentation/dialogs/bulk_import_employees_dialog_state.dart';
import 'package:shiftly/features/employees/presentation/widgets/excel_employee_parser.dart';

Future<({String name, List<BulkInviteRow> rows})?> pickBulkImportExcel(
  BuildContext context,
) async {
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
    return (
      name: file.name,
      rows: parseEmployeesExcelBytes(await file.readAsBytes()),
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
