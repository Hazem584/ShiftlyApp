import 'package:dio/dio.dart';

import '../domain/team_data.dart';
import '../domain/team_repository.dart';

class ApiTeamRepository implements TeamRepository {
  ApiTeamRepository(this.dio, String workspace, this.member)
    : base = '/workspaces/$workspace';
  final Dio dio;
  final String base, member;
  @override
  Future<bool> access() async {
    final response = await dio.get<Data>('$base/organization/access');
    final data = response.data!;
    return data['memberId'] == member && canManage(data);
  }

  @override
  Future<TeamData> roster(int page, String? unit) async {
    final result = await dio.get<Data>(
      '$base/leadership',
      queryParameters: {'page': page, 'limit': 30, 'unitId': ?unit},
    );
    return TeamData(result.data!);
  }

  @override
  Future<void> action(String id, String path, Data body) async {
    await dio.post<void>('$base/leadership/$id/$path', data: body);
  }
}
