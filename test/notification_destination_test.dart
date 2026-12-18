import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';
import 'package:shiftly/features/chat/domain/repositories/chat_repository.dart';
import 'package:shiftly/features/notifications/domain/repositories/notification_repository.dart';
import 'package:shiftly/features/notifications/presentation/utils/notification_destination.dart';
import 'package:shiftly/features/notifications/presentation/utils/notification_destination_verifier.dart';

const _manager = FeatureSessionScope(
  userId: 'u1',
  workspaceId: 'w1',
  membershipId: 'm1',
  timezone: 'Africa/Cairo',
  role: WorkspaceRole.manager,
);
const _employee = FeatureSessionScope(
  userId: 'u2',
  workspaceId: 'w1',
  membershipId: 'm2',
  timezone: 'Africa/Cairo',
  role: WorkspaceRole.employee,
);

NotificationRecord _notice(
  NotificationType type, [
  Map<String, Object?>? data,
]) => NotificationRecord(
  id: 'n1',
  workspaceId: 'w1',
  type: type,
  title: 't',
  message: 'm',
  data: data,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

class _FakeChat implements ChatRepository {
  _FakeChat({this.group});
  final ChatGroup? group;

  @override
  Future<ChatGroup> getGroup(String workspaceId, String groupId) async =>
      group!;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAttendance implements AttendanceRepository {
  @override
  Future<AttendanceRecordApi> getWorkspaceAttendance(
    String workspaceId,
    String attendanceId,
  ) async => throw Exception('network');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLeave implements LeaveRequestRepository {
  _FakeLeave({required this.record});
  final LeaveRequestRecord record;

  @override
  Future<LeaveRequestRecord> getWorkspace(String workspaceId, String id) async =>
      record;

  @override
  Future<LeaveRequestRecord> getMine(String id) async => record;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('resolveNotificationDestination handles empty IDs and scopes safely', () {
    expect(
      resolveNotificationDestination(
        _manager,
        _notice(NotificationType.supportReply, {'supportTicketId': ''}),
      ),
      isNull,
    );
    expect(
      resolveNotificationDestination(
        _employee,
        _notice(NotificationType.chatMessage, {'groupId': ''}),
      ),
      isNull,
    );
    expect(
      resolveNotificationDestination(
        _manager,
        _notice(NotificationType.supportReply, {'supportTicketId': 't1'}),
      )?.location,
      '/support/t1',
    );
    expect(
      resolveNotificationDestination(
        _employee,
        _notice(NotificationType.chatMessage, {'groupId': 'g1'}),
      )?.location,
      '/employee/chat/g1',
    );
    expect(
      resolveNotificationDestination(
        _employee,
        _notice(NotificationType.fixedShiftReminder, {'assignedShiftId': 's1'}),
      )?.location,
      '/employee?tab=shifts',
    );
    expect(
      resolveNotificationDestination(
        _employee,
        _notice(NotificationType.shiftAssigned, {
          'shiftId': 's1',
          'employeeMembershipId': 'other',
        }),
      ),
      isNull,
    );
    expect(
      resolveNotificationDestination(
        _employee,
        _notice(NotificationType.shiftAssigned, {'assignedShiftId': 's2'}),
      )?.id,
      's2',
    );
    expect(
      resolveNotificationDestination(
        _manager,
        _notice(NotificationType.unknown, {'id': 'x'}),
      ),
      isNull,
    );
  });

  testWidgets('verifyNotificationDestinationExists checks archive, empty ID, and errors', (
    tester,
  ) async {
    late BuildContext ctx;
    final activeGroup = ChatGroup(
      id: 'g1',
      workspaceId: 'w1',
      name: 'Ops',
      memberCount: 2,
      unreadCount: 0,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final archivedGroup = ChatGroup(
      id: 'g1',
      workspaceId: 'w1',
      name: 'Ops',
      memberCount: 2,
      unreadCount: 0,
      archivedAt: DateTime.utc(2026),
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final leave = LeaveRequestRecord(
      id: 'l1',
      workspaceId: 'w1',
      employeeMembershipId: 'm2',
      type: LeaveRequestType.annualLeave,
      status: LeaveRequestStatus.pending,
      startsAt: DateTime.utc(2026),
      endsAt: DateTime.utc(2026),
      reason: 'Vacation',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      employee: const ShiftEmployeeSummary(
        membershipId: 'm2',
        profileId: 'u2',
        role: WorkspaceRole.employee,
        membershipStatus: MembershipStatus.active,
        fullName: 'Employee',
      ),
    );

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ChatRepository>.value(
            value: _FakeChat(group: activeGroup),
          ),
          RepositoryProvider<AttendanceRepository>.value(
            value: _FakeAttendance(),
          ),
          RepositoryProvider<LeaveRequestRepository>.value(
            value: _FakeLeave(record: leave),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(
      await verifyNotificationDestinationExists(
        ctx,
        _manager,
        const NotificationDestination(
          id: 'g1',
          location: '/chat/g1',
          kind: NotificationDestinationKind.chatGroup,
        ),
      ),
      isTrue,
    );
    expect(
      await verifyNotificationDestinationExists(
        ctx,
        _manager,
        const NotificationDestination(
          id: '',
          location: '/chat/',
          kind: NotificationDestinationKind.chatGroup,
        ),
      ),
      isFalse,
    );
    expect(
      await verifyNotificationDestinationExists(
        ctx,
        _manager,
        const NotificationDestination(
          id: 'a1',
          location: '/attendance',
          kind: NotificationDestinationKind.managerAttendance,
        ),
      ),
      isFalse,
    );
    expect(
      await verifyNotificationDestinationExists(
        ctx,
        _employee,
        const NotificationDestination(
          id: 'l1',
          location: '/employee?tab=leave',
          kind: NotificationDestinationKind.employeeLeave,
        ),
      ),
      isTrue,
    );

    await tester.pumpWidget(
      RepositoryProvider<ChatRepository>.value(
        value: _FakeChat(group: archivedGroup),
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(
      await verifyNotificationDestinationExists(
        ctx,
        _manager,
        const NotificationDestination(
          id: 'g1',
          location: '/chat/g1',
          kind: NotificationDestinationKind.chatGroup,
        ),
      ),
      isFalse,
    );
  });
}
