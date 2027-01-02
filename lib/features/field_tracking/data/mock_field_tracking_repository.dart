import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

class MockFieldTrackingRepository implements FieldTrackingRepository {
  const MockFieldTrackingRepository();

  @override
  Future<FieldTrackingPoint> recordPoint({
    required String attendanceId,
    required String kind,
    required double latitude,
    required double longitude,
    int? accuracyMeters,
    String? clientName,
    String? note,
  }) async => FieldTrackingPoint(
    id: 'mock-point',
    attendanceId: attendanceId,
    employeeMembershipId: 'mock-member',
    kind: kind,
    latitude: latitude,
    longitude: longitude,
    accuracyMeters: accuracyMeters,
    clientName: clientName,
    note: note,
    recordedAt: DateTime.now().toUtc(),
  );

  @override
  Future<List<LiveFieldEmployee>> getLiveMap(String workspaceId) async =>
      const [];
}
