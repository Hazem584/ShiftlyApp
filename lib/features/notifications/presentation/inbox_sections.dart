import 'package:shiftly/core/utils/workspace_time.dart';

import '../domain/entities/notification_record.dart';
import '../domain/entities/notification_type.dart';

Map<(String, String), List<NotificationRecord>> inboxSections(
  List<NotificationRecord> rows,
  String timezone,
) {
  final result = <(String, String), List<NotificationRecord>>{};
  for (final item
      in rows.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))) {
    final category = switch (item.type) {
      NotificationType.leaveRequestCreated ||
      NotificationType.leaveRequestApproved ||
      NotificationType.leaveRequestRejected => 'Leave requests',
      NotificationType.employeeLateAlert ||
      NotificationType.attendanceClockedIn ||
      NotificationType.attendanceClockedOut ||
      NotificationType.clockOutReminder ||
      NotificationType.attendanceCorrectionCreated ||
      NotificationType.attendanceCorrectionReviewed => 'Attendance',
      NotificationType.shiftAssigned ||
      NotificationType.shiftCancelled ||
      NotificationType.shiftReminder ||
      NotificationType.shiftUpdated ||
      NotificationType.fixedShiftReminder => 'Shifts',
      NotificationType.chatMessage => 'Chat',
      NotificationType.taskReminder => 'Tasks',
      NotificationType.supportReply => 'Support',
      _ => 'Team updates',
    };
    final day = WorkspaceTime.dateKey(item.createdAt, timezone);
    (result[(day, category)] ??= []).add(item);
  }
  return result;
}
