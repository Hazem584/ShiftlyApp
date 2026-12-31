import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';

import 'workspace_activity_card.dart';
import 'workspace_activity_filters.dart';

class WorkspaceActivityLogContent extends StatelessWidget {
  const WorkspaceActivityLogContent({
    super.key,
    required this.category,
    required this.loading,
    required this.error,
    required this.items,
    required this.onRefresh,
    required this.onCategory,
    this.hasNext = false,
    this.loadingMore = false,
    this.onLoadMore,
  });

  final String category;
  final bool loading, hasNext, loadingMore;
  final String? error;
  final List<WorkspaceActivityLog> items;
  final Future<void> Function() onRefresh;
  final VoidCallback? onLoadMore;
  final ValueChanged<String> onCategory;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr('Workspace activity log'))),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: DashboardRefresh(
          onRefresh: onRefresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: loading || error != null || items.isEmpty
                ? 2
                : items.length + (hasNext ? 2 : 1),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return workspaceActivityFilters(context, category, onCategory);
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
              if (index == items.length + 1) {
                return OutlinedButton(
                  onPressed: loadingMore ? null : onLoadMore,
                  child: Text(context.tr('Load more')),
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
