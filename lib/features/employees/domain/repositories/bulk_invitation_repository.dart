import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';

abstract interface class BulkInvitationRepository {
  Future<BulkInviteSummary> bulkInvite(
    String workspaceId,
    List<BulkInviteRow> items,
  );
}
