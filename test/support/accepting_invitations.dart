import 'package:flutter/foundation.dart';
import 'package:shiftly/features/invitations/domain/repositories/invitation_repository.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_repository.dart';

class AcceptingInvitations implements InvitationRepository {
  String? acceptedId;
  String? declinedId;
  bool declined = false;
  @override
  Future<WorkspaceRecord> acceptInvitationById(String invitationId) {
    acceptedId = invitationId;
    return acceptInvitation('unused');
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    declinedId = invitationId;
    declined = true;
  }

  String? acceptedToken;
  VoidCallback? onAccepted;

  @override
  Future<WorkspaceRecord> acceptInvitation(String inviteToken) async {
    acceptedToken = inviteToken;
    onAccepted?.call();
    return const WorkspaceRecord(
      id: 'accepted-workspace',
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
  Future<List<WorkspaceInvitation>> listMyInvitations() async => declined
      ? const []
      : const [
          WorkspaceInvitation(
            id: 'invitation-id',
            workspaceId: 'accepted-workspace',
            status: InvitationStatus.pending,
            workspace: WorkspaceRecord(
              id: 'accepted-workspace',
              name: 'Accepted workspace',
              code: 'ACCEPTED',
              timezone: 'Africa/Cairo',
              role: WorkspaceAccessRole.employee,
              status: WorkspaceAccessStatus.invited,
            ),
          ),
        ];

  @override
  Future<List<WorkspaceInvitation>> listWorkspaceInvitations({
    required String workspaceId,
    InvitationStatus? status,
  }) => throw UnimplementedError();
}
