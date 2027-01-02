import 'package:shiftly/features/field_tracking/domain/entities/field_tracking_point.dart';
import 'package:shiftly/features/field_tracking/domain/entities/live_field_employee.dart';

export 'package:shiftly/features/field_tracking/domain/entities/field_tracking_point.dart';
export 'package:shiftly/features/field_tracking/domain/entities/live_field_employee.dart';

abstract interface class FieldTrackingRepository {
  Future<FieldTrackingPoint> recordPoint({
    required String attendanceId,
    required String kind,
    required double latitude,
    required double longitude,
    int? accuracyMeters,
    String? clientName,
    String? note,
  });

  Future<List<LiveFieldEmployee>> getLiveMap(String workspaceId);
}
