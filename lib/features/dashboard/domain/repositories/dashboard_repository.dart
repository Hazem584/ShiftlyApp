import 'package:shiftly/features/dashboard/domain/entities/dashboard_models.dart';

export 'package:shiftly/features/dashboard/domain/entities/dashboard_models.dart';

abstract interface class DashboardRepository {
  Future<ManagerDashboardData> getManagerDashboard(String workspaceId);
  Future<EmployeeDashboardData> getEmployeeDashboard(String workspaceId);
  Future<LaborRadarData?> getLaborRadar(String workspaceId) async => null;
  Future<List<AnomalyRadarItem>> getAnomalyRadar(String workspaceId) async =>
      const [];
  Future<CopilotReply> askCopilot(
    String workspaceId,
    String question, {
    String locale = 'en',
    List<({bool user, String text})> history = const [],
  }) async => const CopilotReply(answer: '', intent: 'SUMMARY');
}
