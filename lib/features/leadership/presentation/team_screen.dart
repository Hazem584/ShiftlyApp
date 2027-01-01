import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';

import 'bulk.dart';
import 'member_tile.dart';
import 'review_tile.dart';
import 'team_cubit.dart';
import 'team_filters.dart';
import 'team_state.dart';
import 'team_stats.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen(this.state, {super.key});
  final TeamState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeamCubit>(), team = state.team;
    if (team == null) return teamLoading(context, state.failed);
    final tabs = [
      'My team',
      if (team.requests.isNotEmpty) 'Approvals',
      if (team.tracked.isNotEmpty) 'Team insights',
    ];
    return DefaultTabController(
      key: ValueKey(tabs.join()),
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('My team')),
          actions: [
            if (team.people.any(
              (p) => p['rights'].contains('attendance.punch'),
            ))
              IconButton(
                tooltip: context.tr('Bulk attendance'),
                onPressed: () => bulk(context, team),
                icon: const Icon(Icons.checklist),
              ),
            IconButton(
              onPressed: cubit.refresh,
              tooltip: context.tr('Refresh'),
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: tabs.length < 2
              ? null
              : TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [for (final t in tabs) Tab(text: context.tr(t))],
                ),
        ),
        body: AbsorbPointer(
          absorbing: state.busy,
          child: Column(
            children: [
              if (state.busy) const LinearProgressIndicator(),
              ...teamFilters(context, state),
              Expanded(
                child: TabBarView(
                  children: [
                    DashboardRefresh(
                      onRefresh: cubit.refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(12),
                        children: [
                          if (team.people.isEmpty)
                            Center(child: Text(context.tr('No team members'))),
                          for (final p in team.people)
                            MemberTile(person: p, team: team),
                        ],
                      ),
                    ),
                    if (team.requests.isNotEmpty)
                      ListView(
                        children: [
                          for (final pair in team.requests)
                            reviewTile(context, pair, team.zone),
                        ],
                      ),
                    if (team.tracked.isNotEmpty) teamStats(context, team),
                  ],
                ),
              ),
              ...teamFilters(context, state, footer: true),
            ],
          ),
        ),
      ),
    );
  }
}
