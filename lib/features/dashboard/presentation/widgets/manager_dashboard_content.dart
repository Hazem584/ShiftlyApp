import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/refresh_progress_bar.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/dashboard_actions.dart';
import 'package:shiftly/features/dashboard/presentation/widgets/manager_dashboard_header.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_overview.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_expiring_documents_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_punctuality_card.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_radar_cards.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_review_summary.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_setup_wizard_card.dart';

import 'manager_focus.dart';

class ManagerDashboardContent extends StatelessWidget {
  const ManagerDashboardContent({
    required this.data,
    required this.state,
    super.key,
  });
  final ManagerDashboardData data;
  final DashboardLoaded state;

  @override
  Widget build(BuildContext context) {
    final scope = context.read<DashboardCubit>().scope;
    return DashboardRefresh(
      onRefresh: () => context.read<DashboardCubit>().load(refresh: true),
      child: ListView(
        key: const Key('dashboard-content'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          ManagerDashboardHeader(
            data: data,
            workspaceName: scope?.workspaceName,
          ),
          const SizedBox(height: 24),
          if (scope != null && scope.workspaceId.isNotEmpty)
            ManagerSetupWizardCard(
              workspaceId: scope.workspaceId,
              summary: data.summary,
            ),
          if (state.failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  context.tr(state.failure!.message),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          RefreshProgressBar(visible: state.refreshing),
          MotionEntry(
            order: 0,
            child: ManagerAttendanceOverview(summary: data.summary),
          ),
          const SizedBox(height: 12),
          MotionEntry(
            order: 1,
            child: ManagerReviewSummary(
              key: ValueKey(('reviews', scope)),
              refreshToken: data.generatedAt,
              workspaceId: scope?.workspaceId ?? '',
            ),
          ),
          const SizedBox(height: 12),
          MotionEntry(order: 2, child: const DashboardActions.manager()),
          ManagerFocus(data),
          if (scope != null && scope.workspaceId.isNotEmpty)
            buildManagerRadarCards(
              workspaceId: scope.workspaceId,
              refreshToken: data.generatedAt,
            ),
          if (data.summary.totalCheckInsMonth > 0) ...[
            const SizedBox(height: 16),
            MotionEntry(
              order: 3,
              child: ManagerPunctualityCard(summary: data.summary),
            ),
          ],
          if (scope != null && scope.workspaceId.isNotEmpty)
            MotionEntry(
              order: 3,
              child: ManagerExpiringDocumentsCard(
                workspaceId: scope.workspaceId,
              ),
            ),
        ],
      ),
    );
  }
}
