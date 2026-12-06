import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/clock_time.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_activity_repository.dart';

class WorkspaceActivityLogScreen extends StatefulWidget {
  const WorkspaceActivityLogScreen({required this.workspaceId, super.key});
  final String workspaceId;

  @override
  State<WorkspaceActivityLogScreen> createState() =>
      _WorkspaceActivityLogScreenState();
}

class _WorkspaceActivityLogScreenState
    extends State<WorkspaceActivityLogScreen> {
  String _category = '';
  bool _loading = true;
  String? _error;
  List<WorkspaceActivityLog> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<WorkspaceActivityRepository>()) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final res = await getIt<WorkspaceActivityRepository>().list(
        widget.workspaceId,
        category: _category,
      );
      if (mounted) setState(() => (_items = res.items, _loading = false));
    } catch (e) {
      if (mounted) setState(() => (_loading = false, _error = ApiErrorParser.parse(e).message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    const filters = [
      ('', 'All'), ('PAYROLL', 'Payroll'), ('SHIFTS', 'Shifts'),
      ('LEAVES', 'Leaves'), ('HOLIDAYS', 'Public holidays'), ('DOCUMENTS', 'Documents & contracts'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Workspace activity log'))),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final f in filters)
                ChoiceChip(
                  label: Text(context.tr(f.$2)),
                  selected: _category == f.$1,
                  onSelected: (_) { setState(() => _category = f.$1); _load(); },
                ),
            ]),
            const SizedBox(height: 16),
            if (_loading) const AppContentLoading(rows: 4)
            else if (_error != null) Center(child: FilledButton(onPressed: _load, child: Text(context.tr('Retry'))))
            else if (_items.isEmpty) Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(context.tr('No workspace activity recorded yet.'))))
            else for (final item in _items) Card(
              child: ListTile(
                leading: const Icon(Icons.history_rounded),
                title: Text(item.summary),
                subtitle: Text(
                  '${item.actorName ?? item.actorEmail ?? ''} · ${item.createdAt.toLocal().toString().substring(0, 16)} · ${ClockTime.wallTime(item.createdAt.toLocal(), locale: locale)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
