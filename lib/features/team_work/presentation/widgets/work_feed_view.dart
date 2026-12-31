import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';

import 'work_feed_cards.dart';

class WorkFeedView<T> extends StatelessWidget {
  const WorkFeedView({
    super.key,
    required this.cubit,
    required this.itemBuilder,
    this.header,
    this.animateReviews = false,
    this.itemFilter,
    this.itemSorter,
  });
  final WorkFeedCubit<T> cubit;
  final Widget Function(BuildContext, T, bool) itemBuilder;
  final Widget? header;
  final bool animateReviews;
  final bool Function(T)? itemFilter;
  final int Function(T, T)? itemSorter;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorkFeedCubit<T>, WorkFeedState<T>>(
        bloc: cubit,
        builder: (context, state) {
          final visible = itemFilter == null
              ? List<T>.of(state.items)
              : state.items.where(itemFilter!).toList();
          if (itemSorter != null) visible.sort(itemSorter);
          final body = state.loading && visible.isEmpty
              ? const AppContentLoading(key: ValueKey('feed-loading'), rows: 2)
              : visible.isEmpty && state.error == null
              ? const EmptyState(
                  key: ValueKey('feed-empty'),
                  icon: Icons.check_circle_outline_rounded,
                  title: 'All caught up',
                  message: 'Nothing to follow up here.',
                )
              : Column(
                  key: const ValueKey('feed-content'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    buildFeedCards([
                      for (final item in visible)
                        itemBuilder(context, item, state.busyId != null),
                    ], animateReviews: animateReviews),
                    if (state.hasMore)
                      TextButton(
                        onPressed: state.loadingMore
                            ? null
                            : () => cubit.load(more: true),
                        child: Text(context.tr('Load more')),
                      ),
                  ],
                );
          return DashboardRefresh(
            onRefresh: () {
              ShortTtlCache.clearAll();
              return cubit.load();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                ?header,
                if (state.notice != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(context.tr(state.notice!)),
                  ),
                if (state.error != null)
                  MaterialBanner(
                    content: Text(context.tr(state.error!)),
                    actions: [
                      TextButton(
                        onPressed: cubit.load,
                        child: Text(context.tr('Retry')),
                      ),
                    ],
                  ),
                RefreshProgressBar(
                  visible: state.loading && visible.isNotEmpty,
                ),
                AnimatedFadeSwitch(child: body),
              ],
            ),
          );
        },
      );
}
