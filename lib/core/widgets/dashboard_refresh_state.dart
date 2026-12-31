import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

import 'brand_logo.dart';
import 'dashboard_refresh.dart';
import 'motion_helpers.dart';

class DashboardRefreshState extends State<DashboardRefresh> {
  bool refreshing = false;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        RefreshIndicator(
          color: colors.onPrimaryContainer,
          backgroundColor: colors.primaryContainer,
          strokeWidth: 3,
          elevation: 2,
          displacement: 48,
          onRefresh: () async {
            hapticSelection();
            setState(() => refreshing = true);
            try {
              await widget.onRefresh();
            } finally {
              if (mounted) setState(() => refreshing = false);
            }
          },
          child: widget.child,
        ),
        if (refreshing)
          Positioned(
            top: 63,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: .5, end: 1),
                  duration: motionDuration(context, 250),
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: const BrandLogo(size: 18),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
