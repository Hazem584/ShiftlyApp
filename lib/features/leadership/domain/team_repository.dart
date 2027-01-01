import 'team_data.dart';

abstract interface class TeamRepository {
  Future<bool> access();
  Future<TeamData> roster(int page, String? unit);
  Future<void> action(String id, String path, Data body);
}
