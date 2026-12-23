import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/invitations/domain/repositories/invitation_repository.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_repository.dart';

const invitation = WorkspaceInvitation(
  id: 'invitation-1',
  workspaceId: 'workspace-2',
  status: InvitationStatus.pending,
);

class FakeInvitationRepository implements InvitationRepository {
  FakeInvitationRepository({this.acceptError});

  final Object? acceptError;
  int acceptCalls = 0;
  String? acceptedId;
  String? declinedId;
  Future<void>? declineGate;
  List<WorkspaceInvitation> items = const [invitation];
  @override
  Future<WorkspaceRecord> acceptInvitationById(String invitationId) {
    acceptedId = invitationId;
    return acceptInvitation(invitationId);
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    declinedId = invitationId;
    await declineGate;
    if (acceptError case final Object error) throw error;
    items = items.where((item) => item.id != invitationId).toList();
  }

  @override
  Future<WorkspaceRecord> acceptInvitation(String inviteToken) async {
    acceptCalls += 1;
    if (acceptError case final Object error) throw error;
    return const WorkspaceRecord(
      id: 'workspace-2',
      name: 'Accepted workspace',
      code: 'ACCEPTED',
      timezone: 'Africa/Cairo',
      role: WorkspaceAccessRole.employee,
      status: WorkspaceAccessStatus.active,
    );
  }

  @override
  Future<WorkspaceInvitation> createInvitation({
    required String workspaceId,
    required String email,
    String? jobTitle,
  }) => throw UnimplementedError();

  @override
  Future<List<WorkspaceInvitation>> listMyInvitations() async => items;

  @override
  Future<List<WorkspaceInvitation>> listWorkspaceInvitations({
    required String workspaceId,
    InvitationStatus? status,
  }) => throw UnimplementedError();
}
