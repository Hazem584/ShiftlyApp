import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';

class OfflinePunchItem {
  const OfflinePunchItem({
    required this.id,
    required this.kind,
    required this.userId,
    required this.workspaceId,
    required this.membershipId,
    required this.recordedAt,
    this.templateId,
    this.clientAttendanceId,
    this.assignmentId,
    this.extraAuthorizationId,
    this.attendanceId,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.isMocked,
    this.hasSelfie = false,
    this.rejected = false,
  });

  final String id;
  final String kind; // 'clock_in' | 'clock_out'
  final String userId;
  final String workspaceId;
  final String membershipId;
  final DateTime recordedAt;
  final String? templateId;
  final String? clientAttendanceId;
  final String? assignmentId;
  final String? extraAuthorizationId;
  final String? attendanceId;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final bool? isMocked;
  final bool hasSelfie, rejected;

  AttendanceLocationPoint? get toLocation =>
      latitude != null && longitude != null
      ? AttendanceLocationPoint(
          latitude: latitude!,
          longitude: longitude!,
          accuracyMeters: accuracyMeters,
          isMocked: isMocked ?? false,
        )
      : null;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind,
    'userId': userId,
    'workspaceId': workspaceId,
    'membershipId': membershipId,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
    'templateId': ?templateId,
    'clientAttendanceId': ?clientAttendanceId,
    'assignmentId': ?assignmentId,
    'extraAuthorizationId': ?extraAuthorizationId,
    'attendanceId': ?attendanceId,
    'latitude': ?latitude,
    'longitude': ?longitude,
    'accuracyMeters': ?accuracyMeters,
    'isMocked': ?isMocked,
    'hasSelfie': hasSelfie,
    'rejected': rejected,
  };

  factory OfflinePunchItem.fromJson(Map<String, Object?> json) =>
      OfflinePunchItem(
        id: json['id'] as String,
        kind: json['kind'] as String,
        userId: json['userId'] as String,
        workspaceId: json['workspaceId'] as String,
        membershipId: json['membershipId'] as String,
        recordedAt: DateTime.parse(json['recordedAt'] as String).toUtc(),
        templateId: json['templateId'] as String?,
        clientAttendanceId: json['clientAttendanceId'] as String?,
        assignmentId: json['assignmentId'] as String?,
        extraAuthorizationId: json['extraAuthorizationId'] as String?,
        attendanceId: json['attendanceId'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble(),
        isMocked: json['isMocked'] as bool?,
        hasSelfie: json['hasSelfie'] == true,
        rejected: json['rejected'] == true,
      );
}
