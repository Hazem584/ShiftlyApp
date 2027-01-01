class AnomalyRadarItem {
  const AnomalyRadarItem({
    required this.id,
    required this.kind,
    required this.severity,
    required this.title,
    required this.detail,
    this.employeeName,
    this.membershipId,
  });

  final String id;
  final String kind;
  final String severity;
  final String title;
  final String detail;
  final String? employeeName;
  final String? membershipId;

  bool get isHigh => severity == 'HIGH';

  factory AnomalyRadarItem.fromJson(Map<String, Object?> json) =>
      AnomalyRadarItem(
        id: (json['id'] ?? '').toString(),
        kind: (json['kind'] ?? '').toString(),
        severity: (json['severity'] ?? 'MEDIUM').toString(),
        title: (json['title'] ?? '').toString(),
        detail: (json['detail'] ?? '').toString(),
        employeeName: json['employeeName'] as String?,
        membershipId: json['membershipId'] as String?,
      );
}
