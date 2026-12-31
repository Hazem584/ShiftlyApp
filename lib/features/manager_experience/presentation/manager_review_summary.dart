import 'package:flutter/material.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_review_summary_state.dart';

class ManagerReviewSummary extends StatefulWidget {
  const ManagerReviewSummary({
    required this.workspaceId,
    this.refreshToken,
    super.key,
  });

  final String workspaceId;
  final Object? refreshToken;

  @override
  State<ManagerReviewSummary> createState() => ManagerReviewSummaryState();
}
