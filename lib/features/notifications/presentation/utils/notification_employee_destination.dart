import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/notifications/domain/repositories/notification_repository.dart';
import 'package:shiftly/features/notifications/presentation/utils/notification_destination.dart';

String readNotificationId(Map<String, Object?> data, String key) =>
    data[key] is String ? data[key]! as String : '';

NotificationDestination? resolveEmployeeDestination(
  FeatureSessionScope scope,
  NotificationType type,
  Map<String, Object?> data,
) => switch (type) {
  NotificationType.fixedShiftReminder when scope.isEmployee =>
    NotificationDestination(
      id: readNotificationId(
        data,
        data.containsKey('assignedShiftId')
            ? 'assignedShiftId'
            : 'assignmentId',
      ),
      location: '/employee?tab=shifts',
      kind: NotificationDestinationKind.teamWork,
    ),
  NotificationType.clockOutReminder when scope.isEmployee =>
    NotificationDestination(
      id: readNotificationId(data, 'attendanceId'),
      location: '/employee?tab=shifts',
      kind: NotificationDestinationKind.teamWork,
    ),
  NotificationType.shiftAssigned ||
  NotificationType.shiftUpdated ||
  NotificationType.shiftCancelled ||
  NotificationType.shiftReminder when scope.isEmployee => _shiftDestination(
    scope,
    data,
  ),
  NotificationType.leaveRequestApproved || NotificationType.leaveRequestRejected
      when scope.isEmployee =>
    NotificationDestination(
      id: readNotificationId(data, 'leaveRequestId'),
      location: '/employee?tab=leave',
      kind: NotificationDestinationKind.employeeLeave,
    ),
  _ => null,
};

NotificationDestination? _shiftDestination(
  FeatureSessionScope scope,
  Map<String, Object?> data,
) {
  final memberId = readNotificationId(data, 'employeeMembershipId');
  if (memberId.isNotEmpty && memberId != scope.membershipId) return null;
  final key = data.containsKey('assignedShiftId')
      ? 'assignedShiftId'
      : 'shiftId';
  return NotificationDestination(
    id: readNotificationId(data, key),
    location: '/employee?tab=shifts',
    kind: NotificationDestinationKind.employeeShift,
  );
}
