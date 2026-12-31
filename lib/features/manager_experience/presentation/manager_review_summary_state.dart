import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';
import 'package:shiftly/core/widgets/animated_number_text.dart';
import 'package:shiftly/core/widgets/dashboard_card_loading.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_review_summary.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_review_summary_tile.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

class ManagerReviewSummaryState extends State<ManagerReviewSummary> {
  late Future<WorkPage<WorkTask>>? _future = _load();

  Future<WorkPage<WorkTask>>? _load() =>
      getIt.isRegistered<TeamWorkRepository>()
      ? getIt<TeamWorkRepository>().tasks(widget.workspaceId)
      : null;

  @override
  void didUpdateWidget(covariant ManagerReviewSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.workspaceId != widget.workspaceId) {
      _future = _load();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<WorkPage<WorkTask>>(
    future: _future,
    builder: (context, snapshot) {
      final tasks = snapshot.data?.items.where((t) => t.needsDecision).toList();
      final loading =
          snapshot.connectionState == ConnectionState.waiting &&
          !snapshot.hasData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Needs your review'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              AnimatedFadeSwitch(
                child: tasks == null
                    ? const SizedBox.shrink(key: ValueKey('review-count-empty'))
                    : Chip(
                        key: const ValueKey('review-count-chip'),
                        label: AnimatedNumberText(
                          value: tasks.length.toDouble(),
                          format: (v) => context.tr('{count} pending', {
                            'count': '${v.round()}',
                          }),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedFadeSwitch(
            child: loading
                ? const DashboardCardLoading(
                    key: ValueKey('review-loading'),
                    kind: DashboardCardKind.tile,
                  )
                : ManagerReviewSummaryTile(
                    key: const ValueKey('review-loaded'),
                    tasks: tasks,
                  ),
          ),
          if (snapshot.hasError)
            TextButton(
              onPressed: () => setState(() => _future = _load()),
              child: Text(context.tr('Could not refresh reviews. Retry')),
            ),
        ],
      );
    },
  );
}
