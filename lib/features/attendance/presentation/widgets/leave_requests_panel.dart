import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/attendance/presentation/cubit/leave_requests_cubit.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_request_card.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_request_filters.dart';
import 'package:shiftly/features/attendance/presentation/widgets/leave_requests_heading.dart';

class LeaveRequestsPanel extends StatelessWidget {
  const LeaveRequestsPanel({required this.timezone, super.key});
  final String timezone;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LeaveRequestsCubit, LeaveRequestsState>(
        builder: (context, state) {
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
                if (state.requests.isEmpty)
                  EmptyState(
                    icon: Icons.event_available_outlined,
                    title: context.tr('All caught up'),
                    message:
                        'New employee requests will appear here for review.',
                  )
                else ...[
                  LeaveRequestsHeading(count: state.requests.length),
                  const SizedBox(height: AppSpacing.s),
                  for (final request in state.requests) ...[
                    LeaveRequestCard(
                      request: request,
                      updating: state.reviewingIds.contains(request.id),
                      timezone: timezone,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (state.hasMore)
                    OutlinedButton(
                      onPressed: state.loadingMore
                          ? null
                          : context.read<LeaveRequestsCubit>().loadMore,
                      child: state.loadingMore
                          ? const SizedBox.square(
                              dimension: 20,
                              child: BusyIndicator(),
                            )
                          : Text(context.tr('Load more')),
                    ),
                ],
              ],
            );
          }
          return AnimatedFadeSwitch(child: child);
        },
      );
}
