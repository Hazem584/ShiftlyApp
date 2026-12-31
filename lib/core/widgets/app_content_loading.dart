import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/app_shimmer.dart';
import 'package:shiftly/core/widgets/dashboard_skeleton.dart';

class AppContentLoading extends StatelessWidget {
  const AppContentLoading({
    this.rows = 4,
    this.label = "Loading content",
    this.compact = false,
    super.key,
  });
  final int rows;
  final String label;
  final bool compact;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.all(compact ? 0 : 16),
    primary: false,
    child: AppShimmer(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label == 'Loading report' || label == 'Loading attendance') ...[
            const DashboardSkeleton(height: 112),
            const SizedBox(height: 16),
          ] else if (!compact)
            Container(
              width: 150,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          if (!compact) const SizedBox(height: 20),
          if (label == 'Loading calendar')
            const DashboardSkeleton(height: 14, width: 120),
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                height: compact ? 76 : 94,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    if (!compact)
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            label == 'Loading conversations' ? 24 : 12,
                          ),
                        ),
                      ),
                    if (!compact) const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 12,
                            width: double.infinity,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 12),
                          FractionallySizedBox(
                            widthFactor: i.isEven ? .65 : .48,
                            child: Container(height: 9, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
