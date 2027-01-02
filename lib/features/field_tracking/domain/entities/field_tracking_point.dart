class FieldTrackingPoint {
  const FieldTrackingPoint({
    required this.id,
    required this.attendanceId,
    required this.employeeMembershipId,
    required this.kind,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.accuracyMeters,
    this.clientName,
    this.note,
  });

  final String id;
  final String attendanceId;
  final String employeeMembershipId;
  final String kind;
  final double latitude;
  final double longitude;
  final int? accuracyMeters;
  final String? clientName;
  final String? note;
  final DateTime recordedAt;

  bool get isVisit => kind == 'VISIT';

  factory FieldTrackingPoint.fromJson(Map<String, Object?> json) =>
      FieldTrackingPoint(
        id: (json['id'] ?? '').toString(),
        attendanceId: (json['attendanceId'] ?? '').toString(),
        employeeMembershipId: (json['employeeMembershipId'] ?? '').toString(),
        kind: (json['kind'] ?? 'PING').toString(),
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        accuracyMeters: (json['accuracyMeters'] as num?)?.toInt(),
        clientName: json['clientName'] as String?,
        note: json['note'] as String?,
        recordedAt:
            DateTime.tryParse((json['recordedAt'] ?? '').toString()) ??
            DateTime.now().toUtc(),
      );
}
