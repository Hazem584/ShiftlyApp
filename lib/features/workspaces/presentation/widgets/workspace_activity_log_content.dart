import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';

import 'workspace_activity_card.dart';

class WorkspaceActivityLogContent extends StatelessWidget {
  const WorkspaceActivityLogContent({
    super.key,
    required this.category,
    required this.loading,
    required this.error,
    required this.items,
    required this.onRefresh,
    required this.onCategory,
  });

  final String category;
  final bool loading;
  final String? error;
  final List<WorkspaceActivityLog> items;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onCategory;

  static const _filters = [
    ('', 'All'),
    ('PAYROLL', 'Payroll'),
    ('SHIFTS', 'Shifts'),
    ('LEAVES', 'Leaves'),
    ('HOLIDAYS', 'Public holidays'),
    ('DOCUMENTS', 'Documents & contracts'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr('Workspace activity log'))),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: loading || error != null || items.isEmpty
                ? 2
                : items.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final (value, label) in _filters)
                      ChoiceChip(
                        label: Text(context.tr(label)),
                        selected: category == value,
                        onSelected: (_) => onCategory(value),
                      ),
                  ],
                );
              }
              if (loading) return const AppContentLoading(rows: 4);
              if (error case final message?) {
                return SurfaceCard(
                  child: Column(
                    spacing: 8,
                    children: [
                      Text(context.tr(message)),
                      OutlinedButton(
                        onPressed: onRefresh,
                        child: Text(context.tr('Retry')),
                      ),
                    ],
                  ),
                );
              }
              if (items.isEmpty) {
                return SurfaceCard(
                  child: Text(
                    context.tr('No workspace activity recorded yet.'),
                  ),
                );
              }
              return buildWorkspaceActivityCard(context, items[index - 1]);
            },
          ),
        ),
      ),
    ),
  );
}
