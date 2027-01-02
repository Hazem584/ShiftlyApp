import 'package:dio/dio.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository(this._dio);
  final Dio _dio;

  @override
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId) =>
      _request(() async {
        final response = await _dio.get<Object?>(
          '/workspaces/$workspaceId/dashboard',
        );
        return ManagerDashboardData.fromJson(
          ApiModelParser.map(response.data, 'managerDashboard'),
        );
      });

  @override
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId) =>
      _request(() async {
        final response = await _dio.get<Object?>(
          '/dashboard/me',
          queryParameters: {'workspaceId': workspaceId},
        );
        return EmployeeDashboardData.fromJson(
          ApiModelParser.map(response.data, 'employeeDashboard'),
        );
      });

  @override
  Future<LaborRadarData?> getLaborRadar(String workspaceId) =>
      _request(() async {
        final response = await _dio.get<Object?>(
          '/workspaces/$workspaceId/dashboard/labor-radar',
        );
        return LaborRadarData.fromJson(ApiModelParser.map(response.data));
      });

  @override
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) =>
      _request(() async {
        final response = await _dio.get<Object?>(
          '/workspaces/$workspaceId/dashboard/anomaly-radar',
        );
        final raw = ApiModelParser.map(response.data)['anomalies'];
        if (raw is! List) return const [];
        return raw
            .whereType<Map<Object?, Object?>>()
            .map(
              (item) => AnomalyRadarItem.fromJson(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList(growable: false);
      });

  @override
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
    List<({bool user, String text})> history = const [],
  }) => _request(() async {
    final turns = history.length > 6
        ? history.sublist(history.length - 6)
        : history;
    final response = await _dio.post<Object?>(
      '/workspaces/$workspaceId/dashboard/copilot',
      data: {
        'question': question,
        'locale': locale,
        if (turns.isNotEmpty)
          'history': [
            for (final m in turns)
              {'role': m.user ? 'user' : 'assistant', 'text': m.text},
          ],
      },
    );
    return CopilotReply.fromJson(ApiModelParser.map(response.data));
  });

  Future<T> _request<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error) {
      throw ApiErrorParser.parse(error);
    }
  }
}
