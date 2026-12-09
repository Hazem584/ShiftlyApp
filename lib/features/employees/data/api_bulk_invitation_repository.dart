import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';
import 'package:shiftly/features/employees/domain/repositories/bulk_invitation_repository.dart';

class ApiBulkInvitationRepository extends ApiWorkforceBase
    implements BulkInvitationRepository {
  ApiBulkInvitationRepository(super.dio);

  @override
  Future<BulkInviteSummary> bulkInvite(
    String workspaceId,
    List<BulkInviteRow> items,
  ) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/invitations/bulk',
      data: {'items': items.map((e) => e.toJson()).toList(growable: false)},
    );
    return BulkInviteSummary.fromJson(asJsonMap(res.data));
  });
}
