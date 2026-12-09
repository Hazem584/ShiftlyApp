import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';
import 'package:shiftly/features/employees/domain/repositories/bulk_invitation_repository.dart';
import 'package:shiftly/features/employees/presentation/widgets/excel_employee_parser.dart';

Future<bool> showBulkImportEmployeesDialog(
  BuildContext context, {
  required String workspaceId,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (_) => _BulkImportDialog(workspaceId: workspaceId),
  );
  return res == true;
}

class _BulkImportDialog extends StatefulWidget {
  const _BulkImportDialog({required this.workspaceId});
  final String workspaceId;

  @override
  State<_BulkImportDialog> createState() => _BulkImportDialogState();
}

class _BulkImportDialogState extends State<_BulkImportDialog> {
  List<BulkInviteRow> _rows = const [];
  String? _fileName;
  bool _busy = false;

  Future<void> _pickExcel() async {
    const group = XTypeGroup(label: 'Excel', extensions: ['xlsx']);
    final file = await openFile(acceptedTypeGroups: [group]);
    if (file == null || !mounted) return;
    try {
      final bytes = await file.readAsBytes();
      final parsed = parseEmployeesExcelBytes(bytes);
      if (!mounted) return;
      setState(() => (_fileName = file.name, _rows = parsed));
    } catch (_) {
      if (mounted) ToastService.error(context, message: context.tr('Could not read Excel file'));
    }
  }

  Future<void> _submit() async {
    if (_rows.isEmpty || !getIt.isRegistered<BulkInvitationRepository>()) return;
    setState(() => _busy = true);
    try {
      final res = await getIt<BulkInvitationRepository>().bulkInvite(
        widget.workspaceId,
        _rows.take(100).toList(growable: false),
      );
      if (!mounted) return;
      ToastService.success(
        context,
        message: '${context.tr('Bulk import finished')}: ${res.invitedCount} / ${res.invitedCount + res.skippedCount}',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Import employees from Excel')),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('Upload an .xlsx sheet with Email and Job title columns.')),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickExcel,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(_fileName ?? context.tr('Choose Excel file (.xlsx)')),
        ),
        if (_fileName != null) ...[
          const SizedBox(height: 10),
          Text('${context.tr('Valid rows found')}: ${_rows.length}', style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ],
    ),
    actions: [
      TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: Text(context.tr('Cancel'))),
      FilledButton(onPressed: _busy || _rows.isEmpty ? null : _submit, child: Text(context.tr('Send invitations'))),
    ],
  );
}
