import 'field_tracking_point.dart';

class LiveFieldEmployee {
  const LiveFieldEmployee({
    required this.attendanceId,
    required this.membershipId,
    required this.fullName,
    required this.clockInAt,
    this.jobTitle,
    this.latestLatitude,
    this.latestLongitude,
    this.latestAt,
    this.visitCount = 0,
    this.points = const [],
    this.visits = const [],
  });

  final String attendanceId;
  final String membershipId;
  final String fullName;
  final String? jobTitle;
  final DateTime clockInAt;
  final double? latestLatitude;
  final double? latestLongitude;
  final DateTime? latestAt;
  final int visitCount;
  final List<FieldTrackingPoint> points;
  final List<FieldTrackingPoint> visits;

  static List<FieldTrackingPoint> _parsePoints(Object? raw) => raw is List
      ? raw
            .whereType<Map<Object?, Object?>>()
            .map(
              (item) => FieldTrackingPoint.fromJson(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList(growable: false)
      : const [];

  factory LiveFieldEmployee.fromJson(Map<String, Object?> json) =>
      LiveFieldEmployee(
        attendanceId: (json['attendanceId'] ?? '').toString(),
        membershipId: (json['membershipId'] ?? '').toString(),
        fullName: (json['fullName'] ?? 'Employee').toString(),
        jobTitle: json['jobTitle'] as String?,
        clockInAt:
            DateTime.tryParse((json['clockInAt'] ?? '').toString()) ??
            DateTime.now().toUtc(),
        latestLatitude: (json['latestLatitude'] as num?)?.toDouble(),
        latestLongitude: (json['latestLongitude'] as num?)?.toDouble(),
        latestAt: DateTime.tryParse((json['latestAt'] ?? '').toString()),
        visitCount: (json['visitCount'] as num?)?.toInt() ?? 0,
        points: _parsePoints(json['points']),
        visits: _parsePoints(json['visits']),
      );
}
