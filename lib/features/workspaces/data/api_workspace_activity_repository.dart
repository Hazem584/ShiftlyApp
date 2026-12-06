import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_activity_repository.dart';

class ApiWorkspaceActivityRepository extends ApiWorkforceBase
    implements WorkspaceActivityRepository {
  ApiWorkspaceActivityRepository(super.dio);

  @override
  Future<({List<WorkspaceActivityLog> items, bool hasNext})> list(
    String workspaceId, {
    String? category,
    int page = 1,
  }) => request(() async {
    final res = await dio.get<Object?>(
      '/workspaces/$workspaceId/activity-logs',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        'page': page,
      },
    );
    final body = asJsonMap(res.data);
    final items = asJsonList(body['data'])
        .map((e) => WorkspaceActivityLog.fromJson(asJsonMap(e)))
        .toList(growable: false);
    return (items: items, hasNext: body['hasNext'] == true);
  });
}
