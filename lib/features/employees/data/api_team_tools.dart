import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/network/api_endpoints.dart';

import '../domain/repositories/team_tools.dart';
import 'api_workforce_base.dart';
import 'team_export.dart';

mixin ApiTeamTools on ApiWorkforceBase implements TeamTools {
  @override
  Future<void> exportPeople(List<Employee> people) => exportTeam(people);
  @override
  Future<List<String>?> readView(String key) async =>
      (await SharedPreferences.getInstance()).getStringList(key);
  @override
  Future<bool> saveView(String key, List<String> values) async =>
      (await SharedPreferences.getInstance()).setStringList(key, values);
  @override
  Future<TeamData> insights(String ws, String id, String month) => request(
    () async => (await dio.get<TeamData>(
      '${ApiEndpoints.employee(ws, id)}/insights',
      queryParameters: {'month': month},
    )).data!,
  );
  @override
  Future<TeamData> addNote(String ws, String id, String body) => request(
    () async => (await dio.post<TeamData>(
      '${ApiEndpoints.employee(ws, id)}/notes',
      data: {'body': body},
    )).data!,
  );
  @override
  Future<String?> invitation(String ws, String id, bool renew) =>
      request(() async {
        final path = '${ApiEndpoints.workspaceInvitations(ws)}/$id';
        if (renew) {
          return (await dio.post<TeamData>('$path/renew')).data!['inviteToken']
              as String;
        }
        await dio.delete<Object?>(path);
        return null;
      });
  @override
  Future<void> inviteWithPay(
    String ws,
    TeamData fields,
    void Function(String) token,
  ) => request(() async {
    final data = (await dio.post<TeamData>(
      ApiEndpoints.workspaceInvitations(ws),
      data: fields,
    )).data!;
    token(data['inviteToken'] as String);
  });
}
