import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';

class FakeLeave implements LeaveRequestRepository {
  FakeLeave({required this.record});
  final LeaveRequestRecord record;

  @override
  Future<LeaveRequestRecord> getWorkspace(
    String workspaceId,
    String id,
  ) async => record;

  @override
  Future<LeaveRequestRecord> getMine(String id) async => record;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
