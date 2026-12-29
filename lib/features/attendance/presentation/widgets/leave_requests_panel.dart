import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/core/widgets/review_queue.dart';
import 'package:shiftly/features/attendance/presentation/cubit/leave_requests_cubit.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_request_card.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_request_filters.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_requests_heading.dart';
import 'package:shiftly/features/attendance/presentation/widgets/load_more_requests.dart';

class LeaveRequestsPanel extends StatelessWidget {
  const LeaveRequestsPanel({required this.timezone, super.key});
  final String timezone;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<LeaveRequestsCubit, LeaveRequestsState>(
    builder: (context, state) {
      final status = state.query.status;
      final requests = state.requests
          .where((r) => status == null || r.status == status)
          .toList();
      final Widget child;
      if (state.initialLoading) {
        child = const Padding(
          key: ValueKey('leave-loading'),
          padding: EdgeInsets.symmetric(vertical: 48),
          child: AppContentLoading(),
        );
      } else if (state.requests.isEmpty && state.failure != null) {
        child = EmptyState(
          key: const ValueKey('leave-error'),
          icon: Icons.cloud_off_outlined,
          title: context.tr('Could not load requests'),
          message: state.failure!.message,
          action: FilledButton(
            onPressed: context.read<LeaveRequestsCubit>().load,
            child: Text(context.tr('Retry')),
          ),
        );
      } else {
        child = Column(
          key: const Key('leave-request-list'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RefreshProgressBar(visible: state.refreshing),
            LeaveRequestFilters(state: state),
            const SizedBox(height: AppSpacing.m),
            if (state.failure != null) ...[
              Text(
                state.failure!.message,
                style: TextStyle(color: AppPalette.of(context).error),
              ),
              const SizedBox(height: AppSpacing.s),
            ],
            if (requests.isEmpty && !state.hasMore)
              EmptyState(
                icon: Icons.event_available_outlined,
                title: context.tr('All caught up'),
                message: 'New employee requests will appear here for review.',
              )
            else ...[
              LeaveRequestsHeading(
                count: requests.length,
                pending: state.pendingCount,
              ),
              const SizedBox(height: AppSpacing.s),
              ReviewQueue(
                cards: [
                  for (final request in requests)
                    LeaveRequestCard(
                      key: ValueKey(request.id),
                      request: request,
                      updating: state.reviewingIds.contains(request.id),
                      timezone: timezone,
                    ),
                ],
              ),
              if (state.hasMore) loadMoreRequests(context, state.loadingMore),
            ],
          ],
        );
      }
      return AnimatedFadeSwitch(child: child);
    },
  );
}
