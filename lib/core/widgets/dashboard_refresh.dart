import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

class DashboardRefresh extends StatelessWidget {
  const DashboardRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  final Widget child;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      color: colors.onPrimaryContainer,
      backgroundColor: colors.primaryContainer,
      strokeWidth: 3,
      elevation: 2,
      displacement: 48,
      onRefresh: () {
        hapticSelection();
        return onRefresh();
      },
      child: child,
    );
  }
}
