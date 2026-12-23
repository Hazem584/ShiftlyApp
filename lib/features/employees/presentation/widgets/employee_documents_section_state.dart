import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

import 'employee_documents_section_actions.dart';

class EmployeeDocumentsSectionState extends EmployeeDocumentsSectionActions {
  @override
  Widget build(BuildContext context) {
    if (repo == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Documents & contracts'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Add document'),
                  onPressed: add,
                  icon: const Icon(Icons.note_add_outlined),
                ),
              ],
            ),
            if (loading)
              const LinearProgressIndicator()
            else if (docs.isEmpty)
              Text(
                context.tr('No documents added yet.'),
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              for (final d in docs)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.description_outlined,
                    color: _statusColor(context, d.expiryStatus),
                  ),
                  title: Text(d.title),
                  subtitle: Text(_subtitle(context, d)),
                  trailing: buildEmployeeDocumentTrailing(
                    context,
                    repo: repo!,
                    workspaceId: widget.workspaceId,
                    membershipId: widget.membershipId,
                    documentId: d.id,
                    hasFile: d.hasFile,
                    onChanged: load,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(BuildContext ctx, String status) => switch (status) {
    'EXPIRED' => Theme.of(ctx).colorScheme.error,
    'EXPIRING_SOON' => Colors.orange.shade700,
    'VALID' => Colors.green.shade700,
    _ => Theme.of(ctx).colorScheme.primary,
  };

  String _subtitle(BuildContext ctx, EmployeeDocument d) {
    if (d.expiresAt == null) return ctx.tr('No expiry date');
    if (d.expiryStatus == 'EXPIRED') {
      return '${d.expiresAt} · ${ctx.tr('Expired')}';
    }
    if (d.expiryStatus == 'EXPIRING_SOON') {
      return '${d.expiresAt} · ${ctx.tr('Expires soon')} (${d.daysUntilExpiry}d)';
    }
    return d.expiresAt!;
  }
}
