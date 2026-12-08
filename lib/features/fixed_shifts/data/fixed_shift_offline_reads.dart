import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';

import 'api_fixed_shift_parsers.dart';
import 'api_template_eligibility_parser.dart';
import 'offline_eligibility_payload.dart';
import 'offline_fixed_shift_cache.dart';

class FixedShiftOfflineReads {
  FixedShiftOfflineReads(this.dio, this.preferences, this.memberKey);

  final Dio dio;
  final SharedPreferences preferences;
  final String? Function(String)? memberKey;

  Future<TemplateEligibility> eligibility(String workspaceId) => _read(
    workspaceId,
    'eligibility',
    '/shift-templates/eligibility',
    parseTemplateEligibility,
    fromCache: (data) => parseTemplateEligibility(
      refreshOfflineEligibility(data, DateTime.now().toUtc()),
      cached: true,
    ),
  );

  Future<ShiftTemplatePage> templates(
    String workspaceId,
    int page,
    int limit,
  ) => _read(
    workspaceId,
    'templates_${page}_$limit',
    '/shift-templates/me',
    parseShiftTemplatePage,
    extra: {'page': page, 'limit': limit},
    fromCache: (data) => data == null
        ? const ShiftTemplatePage(
            data: [],
            pagination: ApiPagination(
              page: 1,
              limit: 1,
              total: 0,
              totalPages: 0,
            ),
          )
        : parseShiftTemplatePage(data),
  );

  Future<FlexibleAttendance?> current(String workspaceId) => _read(
    workspaceId,
    'current',
    '/attendance/me/current',
    (data) => data == null
        ? null
        : FlexibleAttendance.fromJson(ApiModelParser.map(data)),
  );

  Future<T> _read<T>(
    String workspaceId,
    String resource,
    String path,
    T Function(Object?) parse, {
    Map<String, Object?>? extra,
    T Function(Object?)? fromCache,
  }) async {
    final member = memberKey?.call(workspaceId);
    final key = member == null
        ? null
        : 'shiftly_attendance_v2_${member}_$resource';
    try {
      final response = await dio.get<Object?>(
        path,
        queryParameters: {'workspaceId': workspaceId, ...?extra},
      );
      final result = parse(response.data);
      if (key != null && memberKey?.call(workspaceId) == member) {
        await writeOfflineJsonCache(preferences, key, response.data);
      }
      return result;
    } catch (error) {
      final failure = ApiErrorParser.parse(error);
      if (!isOfflineNetworkError(failure) ||
          key == null ||
          memberKey?.call(workspaceId) != member) {
        throw failure;
      }
      final data = readOfflineJsonCache(preferences, key);
      final cachedNull = preferences.getString(key) == 'null';
      if (data == null && !cachedNull && !resource.startsWith('templates_')) {
        throw failure;
      }
      return (fromCache ?? parse)(data);
    }
  }
}
