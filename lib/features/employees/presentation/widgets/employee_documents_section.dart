import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';
import 'package:shiftly/features/employees/presentation/dialogs/add_employee_document_dialog.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

class EmployeeDocumentsSection extends StatefulWidget {
  const EmployeeDocumentsSection({required this.workspaceId, required this.membershipId, super.key});
  final String workspaceId, membershipId;

  @override
  State<EmployeeDocumentsSection> createState() => _EmployeeDocumentsSectionState();
}

class _EmployeeDocumentsSectionState extends State<EmployeeDocumentsSection> {
  List<EmployeeDocument> _docs = const [];
  bool _loading = true;
  EmployeeDocumentsRepository? get _repo =>
      getIt.isRegistered<EmployeeDocumentsRepository>() ? getIt<EmployeeDocumentsRepository>() : null;

  @override
  void initState() { super.initState(); _load(); }

  @override
  void didUpdateWidget(covariant EmployeeDocumentsSection oldWidget) { super.didUpdateWidget(oldWidget); if (oldWidget.workspaceId != widget.workspaceId || oldWidget.membershipId != widget.membershipId) _load(); }

  Future<void> _load() async {
    final repo = _repo;
    if (repo == null) { setState(() => _loading = false); return; }
    try {
      final list = await repo.listForEmployee(widget.workspaceId, widget.membershipId);
      if (mounted) setState(() { _docs = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final repo = _repo;
    if (repo == null) return;
    final res = await showAddEmployeeDocumentDialog(context);
    if (res == null || !mounted) return;
    try {
      final created = await repo.create(widget.workspaceId, widget.membershipId, type: res.type, title: res.title, documentNumber: res.documentNumber, expiresAt: res.expiresAt);
      if (res.file != null) {
        final f = res.file!;
        try { await repo.uploadFile(widget.workspaceId, widget.membershipId, created.id, bytes: f.bytes, fileName: f.name, mimeType: f.mimeType); }
        catch (e) { if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message); await _load(); return; }
      }
      if (mounted) ToastService.success(context, message: 'Document added.');
      await _load();
    } catch (e) { if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message); }
  }

  @override
  Widget build(BuildContext context) {
    if (_repo == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(context.tr('Documents & contracts'), style: Theme.of(context).textTheme.titleMedium)),
              IconButton(tooltip: context.tr('Add document'), onPressed: _add, icon: const Icon(Icons.note_add_outlined)),
            ]),
            if (_loading) const LinearProgressIndicator()
            else if (_docs.isEmpty) Text(context.tr('No documents added yet.'), style: Theme.of(context).textTheme.bodySmall)
            else for (final d in _docs) ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.description_outlined, color: _statusColor(context, d.expiryStatus)),
              title: Text(d.title), subtitle: Text(_subtitle(context, d)),
              trailing: buildEmployeeDocumentTrailing(context, repo: _repo!, workspaceId: widget.workspaceId, membershipId: widget.membershipId, documentId: d.id, hasFile: d.hasFile, onChanged: _load),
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
    if (d.expiryStatus == 'EXPIRED') return '${d.expiresAt} · ${ctx.tr('Expired')}';
    if (d.expiryStatus == 'EXPIRING_SOON') return '${d.expiresAt} · ${ctx.tr('Expires soon')} (${d.daysUntilExpiry}d)';
    return d.expiresAt!;
  }
}
