import 'package:dio/dio.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

class ApiFieldTrackingRepository implements FieldTrackingRepository {
  ApiFieldTrackingRepository(this._dio);
  final Dio _dio;

  @override
  Future<FieldTrackingPoint> recordPoint({
    required String attendanceId,
    required String kind,
    required double latitude,
    required double longitude,
    int? accuracyMeters,
    String? clientName,
    String? note,
  }) => _request(() async {
    final res = await _dio.post<Object?>(
      '/field-tracking/points',
      data: {
        'attendanceId': attendanceId,
        'kind': kind,
        'latitude': latitude,
        'longitude': longitude,
        'accuracyMeters': ?accuracyMeters,
        'clientName': ?clientName,
        'note': ?note,
      },
    );
    return FieldTrackingPoint.fromJson(ApiModelParser.map(res.data));
  });

  @override
  Future<List<LiveFieldEmployee>> getLiveMap(String workspaceId) =>
      _request(() async {
        final res = await _dio.get<Object?>(
          '/workspaces/$workspaceId/field-tracking/live',
        );
        final raw = ApiModelParser.map(res.data)['employees'];
        if (raw is! List) return const [];
        return raw
            .whereType<Map<Object?, Object?>>()
            .map(
              (item) => LiveFieldEmployee.fromJson(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList(growable: false);
      });

  Future<T> _request<T>(Future<T> Function() op) async {
    try {
      return await op();
    } catch (error) {
      throw ApiErrorParser.parse(error);
    }
  }
}
