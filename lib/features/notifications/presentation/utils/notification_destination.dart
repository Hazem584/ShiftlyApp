import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/notifications/domain/repositories/notification_repository.dart';
import 'package:shiftly/features/notifications/presentation/utils/notification_employee_destination.dart';

enum NotificationDestinationKind {
  support,
  teamWork,
  chatGroup,
  managerAttendance,
  managerLeave,
  employeeShift,
  employeeLeave,
}

class NotificationDestination {
  const NotificationDestination({
    required this.id,
    required this.location,
    required this.kind,
  });
  final String id;
  final String location;
  final NotificationDestinationKind kind;
}

NotificationDestination? resolveNotificationDestination(
  FeatureSessionScope scope,
  NotificationRecord notification,
) {
  final data = notification.data;
  if (data == null || notification.type == NotificationType.unknown) {
    return null;
  }
  return switch (notification.type) {
    NotificationType.teamAnnouncement => NotificationDestination(
      id: readNotificationId(data, 'announcementId'),
      location: '/team-work?tab=announcements',
      kind: NotificationDestinationKind.teamWork,
    ),
    NotificationType.attendanceCorrectionCreated ||
    NotificationType.attendanceCorrectionReviewed => NotificationDestination(
      id: readNotificationId(data, 'correctionId'),
      location: '/team-work?tab=corrections',
      kind: NotificationDestinationKind.teamWork,
    ),
    NotificationType.employeeLateAlert when scope.isManager =>
      NotificationDestination(
        id: readNotificationId(data, 'assignmentId'),
        location: '/attendance',
        kind: NotificationDestinationKind.teamWork,
      ),
    NotificationType.attendanceClockedIn ||
    NotificationType.attendanceClockedOut when scope.isManager =>
      NotificationDestination(
        id: readNotificationId(data, 'attendanceId'),
        location: '/attendance',
        kind: NotificationDestinationKind.managerAttendance,
      ),
    NotificationType.leaveRequestCreated when scope.isManager =>
      NotificationDestination(
        id: readNotificationId(data, 'leaveRequestId'),
        location: '/attendance?tab=leaveRequests',
        kind: NotificationDestinationKind.managerLeave,
      ),
    NotificationType.supportReply => _supportDestination(data),
    NotificationType.chatMessage => _chatDestination(scope, data),
    _ => resolveEmployeeDestination(scope, notification.type, data),
  };
}

NotificationDestination? _supportDestination(Map<String, Object?> data) {
  final id = readNotificationId(data, 'supportTicketId');
  if (id.isEmpty) return null;
  return NotificationDestination(
    id: id,
    location: '/support/$id',
    kind: NotificationDestinationKind.support,
  );
}

NotificationDestination? _chatDestination(
  FeatureSessionScope scope,
  Map<String, Object?> data,
) {
  final id = readNotificationId(data, 'groupId');
  if (id.isEmpty) return null;
  return NotificationDestination(
    id: id,
    location: scope.isManager ? '/chat/$id' : '/employee/chat/$id',
    kind: NotificationDestinationKind.chatGroup,
  );
}
