import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/monitoring/monitoring_gate.dart';
import 'package:shiftly/core/monitoring/monitoring_runtime.dart';
import 'package:shiftly/core/monitoring/release_update_controller.dart';
import 'package:shiftly/core/monitoring/release_update_screen.dart';
import 'package:shiftly/core/monitoring/release_update_state.dart';
import 'package:shiftly/core/widgets/brand_session_loading.dart';

class MonitoringGateState extends State<MonitoringGate> {
  late final MonitoringRuntime _runtime;

  @override
  void initState() {
    super.initState();
    _runtime = MonitoringRuntime(
      api: widget.apiClient,
      authentication: widget.authentication,
      releaseClient: widget.releaseClient,
      openRelease: widget.openRelease,
    )..start();
  }

  @override
  void dispose() {
    _runtime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ReleaseUpdateController, ReleaseUpdateState>(
        bloc: _runtime.updates,
        builder: (context, state) {
          if (state.initial) return const BrandSessionLoading();
          final release = state.visibleRelease;
          final blocked = release != null;
          return Stack(
            fit: StackFit.expand,
            children: [
              Offstage(
                offstage: blocked,
                child: TickerMode(
                  enabled: !blocked,
                  child: ExcludeFocus(excluding: blocked, child: widget.child),
                ),
              ),
              if (release != null)
                ReleaseUpdateScreen(
                  release: release,
                  launching: state.launching,
                  launchFailed: state.launchFailed,
                  attemptedUpdate: state.attemptedUpdate,
                  onUpdate: _runtime.updates.launch,
                  onCheck: () => unawaited(_runtime.checkRelease()),
                  onDefer: () =>
                      _runtime.updates.defer(release['build'] as int),
                ),
            ],
          );
        },
      );
}
