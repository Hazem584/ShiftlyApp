import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

import '../cubit/dashboard_cubit.dart';
import 'live_dashboard.dart';

class LiveDashboardState extends State<LiveDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => timer != null;
  Timer? timer;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void toggle(bool enabled) {
    timer?.cancel();
    setState(
      () => timer = enabled
          ? Timer.periodic(const Duration(minutes: 1), (_) {
              if (!mounted ||
                  WidgetsBinding.instance.lifecycleState !=
                      AppLifecycleState.resumed ||
                  !TickerMode.valuesOf(context).enabled ||
                  ModalRoute.of(context)?.isCurrent == false) {
                return;
              }
              final dashboard = context.read<DashboardCubit>();
              if (dashboard.scope?.isManager == true) {
                dashboard.load(refresh: true, background: true);
              }
            })
          : null,
    );
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(context.tr('Refresh every minute')),
      subtitle: Text(
        context.tr('Updated at {time}', {
          'time': WorkspaceTime.time(
            widget.updated,
            widget.zone,
            locale: Localizations.localeOf(context).toString(),
          ),
        }),
      ),
      value: timer != null,
      onChanged: toggle,
    );
  }
}
