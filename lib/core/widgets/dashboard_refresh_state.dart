import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

import 'dashboard_refresh.dart';
import 'refresh_scene.dart';
import 'scenes/activity.dart';

class DashboardRefreshState extends State<DashboardRefresh> {
  static final bag = SceneBag();
  static Activity next = bag.take();
  RefreshIndicatorStatus? status;
  Activity? scene;
  final _indicator = GlobalKey<RefreshIndicatorState>();
  double pull = 0;
  void change(RefreshIndicatorStatus? value) {
    if (!mounted) return;
    setState(() {
      status = value;
      if (value == RefreshIndicatorStatus.drag) {
        scene = next;
        pull = 0;
      }
    });
  }

  bool scroll(ScrollNotification n) {
    if (n.depth != 0 ||
        n.metrics.axis != Axis.vertical ||
        status != RefreshIndicatorStatus.drag) {
      return false;
    }
    final delta = switch (n) {
      OverscrollNotification() => n.overscroll,
      ScrollUpdateNotification() => n.scrollDelta ?? 0.0,
      _ => 0.0,
    };
    if (delta != 0) {
      setState(
        () => pull =
            (pull +
                    delta *
                        (n.metrics.axisDirection == AxisDirection.up ? 1 : -1) /
                        96)
                .clamp(0.0, 1.0),
      );
    }
    return false;
  }

  Future<void> refresh() async {
    if (!mounted) return;
    setState(() => scene = next);
    next = bag.take();
    hapticSelection();
    try {
      await widget.onRefresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(context.tr('Refresh failed')),
            action: SnackBarAction(
              label: context.tr('Retry'),
              onPressed: () {
                if (mounted) _indicator.currentState?.show();
              },
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dragging = status == RefreshIndicatorStatus.drag;
    final show =
        status != null &&
        status != RefreshIndicatorStatus.canceled &&
        status != RefreshIndicatorStatus.done;
    final height = dragging ? 76 * pull : 76.0;
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: scroll,
          child: RefreshIndicator.noSpinner(
            key: _indicator,
            onStatusChange: change,
            onRefresh: refresh,
            child: widget.child,
          ),
        ),
        if (scene != null)
          refreshScene(context, scene!, show, dragging, height, pull),
      ],
    );
  }
}
