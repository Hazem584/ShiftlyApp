import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';
import 'package:shiftly/features/employees/domain/repositories/bulk_invitation_repository.dart';
import 'package:shiftly/features/employees/presentation/dialogs/bulk_import_employees_dialog.dart';

class BulkImportEmployeesDialogState extends State<BulkImportEmployeesDialog> {
  List<BulkInviteRow> _rows = const [];
  List<String> issues = [];
  String? _fileName;
  bool _busy = false;

  Future<void> _submit() async {
    if (_rows.length > 100 ||
        _rows.isEmpty ||
        !getIt.isRegistered<BulkInvitationRepository>()) {
      return;
    }
    setState(() => _busy = true);
    try {
      final res = await getIt<BulkInvitationRepository>().bulkInvite(
        widget.workspaceId,
        _rows.take(100).toList(growable: false),
      );
      if (!mounted) return;
      ToastService.success(
        context,
        message:
            '${context.tr('Bulk import finished')}: ${res.invitedCount} / ${res.invitedCount + res.skippedCount}',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ToastService.error(context, message: ApiErrorParser.parse(e).message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Import employees from Excel')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(
              'Upload an .xlsx sheet with Email and Job title columns.',
            ),
          ),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () async {
                    final pick = await pickBulkImportExcel(context);
                    if (mounted && pick != null) {
                      setState(() {
                        issues = pick.issues;
                        _fileName = pick.name;
                        _rows = pick.rows;
                      });
                    }
                  },
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(_fileName ?? context.tr('Choose Excel file (.xlsx)')),
          ),
          if (_fileName != null) ...[
            if (_rows.length > 100) Text(context.tr('Use at most 100 rows')),
            ...sheetProblems(context, issues),
            const SizedBox(height: 10),
            Text(
              '${context.tr('Valid rows found')}: ${_rows.length}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: _busy || _rows.length > 100 || _rows.isEmpty
            ? null
            : _submit,
        child: Text(context.tr('Send invitations')),
      ),
    ],
  );
}
