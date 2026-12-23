import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';

DataCell payrollEntryActions(
  BuildContext context,
  PayrollEntry e,
  bool busy,
  ValueChanged<String> onApprove,
  ValueChanged<String> onReject,
  ValueChanged<String> onCancel,
) => DataCell(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (e.status == 'PENDING') ...[
        TextButton(
          onPressed: busy ? null : () => onApprove(e.id),
          child: Text(context.tr('Approve')),
        ),
        TextButton(
          onPressed: busy ? null : () => onReject(e.id),
          child: Text(context.tr('Reject')),
        ),
      ] else if (e.status == 'APPROVED')
        IconButton(
          tooltip: context.tr('Delete'),
          icon: const Icon(Icons.delete_outline, size: 20),
          onPressed: busy ? null : () => onCancel(e.id),
        ),
    ],
  ),
);
