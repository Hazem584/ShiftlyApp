import 'package:dio/dio.dart';
import 'package:shiftly/features/leadership/data/api_team_repository.dart';
import 'package:shiftly/features/leadership/domain/team_repository.dart';

TeamRepository createTeamRepository(Dio dio, String workspace, String member) =>
    ApiTeamRepository(dio, workspace, member);
