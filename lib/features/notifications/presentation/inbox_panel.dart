import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_card_loading.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/empty_state.dart';

import 'cubit/notifications_cubit.dart';
import 'inbox_row.dart';
import 'inbox_sections.dart';

class InboxPanel extends StatelessWidget {
  const InboxPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<NotificationsCubit>();
    final s = cubit.state;
    final groups = inboxSections(
      s.notifications,
      cubit.scope?.timezone ?? 'UTC',
    );
    return DashboardRefresh(
      onRefresh: () => cubit.load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.tr('Notifications'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (s.refreshing) const LinearProgressIndicator(),
          if (s.initialLoading)
            for (var i = 0; i < 3; i++)
              const DashboardCardLoading(kind: DashboardCardKind.tile),
          if (s.failure != null) ...[
            Text(context.tr(s.failure!.message)),
            TextButton(
              onPressed: () => cubit.load(refresh: true),
              child: Text(context.tr('Try again')),
            ),
          ],
          if (!s.initialLoading && s.failure == null && groups.isEmpty)
            const EmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications yet',
              message: 'New updates will appear here',
            ),
          for (final group in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 6),
              child: Text(
                '${group.key.$1}  ·  ${context.tr(group.key.$2)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final item in group.value)
              InboxRow(item, key: ValueKey(item.id)),
          ],
          if (s.hasMore)
            TextButton(
              onPressed: s.loadingMore || s.refreshing ? null : cubit.loadMore,
              child: Text(context.tr('Load more')),
            ),
        ],
      ),
    );
  }
}
