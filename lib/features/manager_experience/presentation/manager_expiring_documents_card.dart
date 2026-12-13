import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

class ManagerExpiringDocumentsCard extends StatefulWidget {
  const ManagerExpiringDocumentsCard({required this.workspaceId, super.key});
  final String workspaceId;

  @override
  State<ManagerExpiringDocumentsCard> createState() =>
      _ManagerExpiringDocumentsCardState();
}

class _ManagerExpiringDocumentsCardState
    extends State<ManagerExpiringDocumentsCard> {
  List<EmployeeDocument> _items = const [];
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ManagerExpiringDocumentsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId) {
      _items = const [];
      _load();
    }
  }

  Future<void> _load() async {
    final gen = ++_generation;
    if (widget.workspaceId.isEmpty ||
        !getIt.isRegistered<EmployeeDocumentsRepository>()) {
      return;
    }
    try {
      final list = await getIt<EmployeeDocumentsRepository>().listExpiring(
        widget.workspaceId,
      );
      if (mounted && gen == _generation) setState(() => _items = list);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
      color: Colors.orange.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${context.tr('Expiring documents')} (${_items.length})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final doc in _items.take(3))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${doc.employeeName ?? ''} · ${doc.title}'),
                subtitle: Text(doc.expiresAt ?? ''),
                trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                onTap: () => context.push('/employees/${doc.employeeMembershipId}'),
              ),
          ],
        ),
      ),
      ),
    );
  }
}
