import 'package:shiftly/core/models/employee.dart';

typedef TeamData = Map<String, dynamic>;

abstract interface class TeamTools {
  Future<void> exportPeople(List<Employee> people);
  Future<List<String>?> readView(String key);
  Future<bool> saveView(String key, List<String> values);
  Future<TeamData> insights(String ws, String id, String month);
  Future<TeamData> addNote(String ws, String id, String body);
  Future<String?> invitation(String ws, String id, bool renew);
  Future<void> inviteWithPay(
    String ws,
    TeamData fields,
    void Function(String) token,
  );
}
