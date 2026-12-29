import 'package:flutter/material.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

(String, IconData, Color) leaveTimelineStyle(
  LeaveRequestStatus status,
  ColorScheme colors,
) => switch (status) {
  LeaveRequestStatus.pending => (
    'Awaiting manager review',
    Icons.schedule,
    colors.primary,
  ),
  LeaveRequestStatus.approved => (
    'Leave approved',
    Icons.check_circle_outline,
    colors.primary,
  ),
  LeaveRequestStatus.rejected => (
    'Leave rejected',
    Icons.cancel_outlined,
    colors.error,
  ),
  LeaveRequestStatus.cancelled => (
    'Request cancelled',
    Icons.block,
    colors.onSurfaceVariant,
  ),
  LeaveRequestStatus.unknown => (
    'Unknown',
    Icons.help_outline,
    colors.onSurfaceVariant,
  ),
};
