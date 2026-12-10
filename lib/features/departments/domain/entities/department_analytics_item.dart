class DepartmentAnalyticsItem {
  const DepartmentAnalyticsItem({
    required this.departmentId,
    required this.name,
    required this.code,
    required this.color,
    required this.memberCount,
    required this.totalCheckIns,
    required this.onTimeCheckIns,
    required this.lateCheckIns,
    required this.punctualityRate,
  });

  final String departmentId;
  final String name;
  final String? code;
  final String color;
  final int memberCount;
  final int totalCheckIns;
  final int onTimeCheckIns;
  final int lateCheckIns;
  final int punctualityRate;

  factory DepartmentAnalyticsItem.fromJson(Map<String, dynamic> json) {
    return DepartmentAnalyticsItem(
      departmentId: json['departmentId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String?,
      color: json['color'] as String? ?? '#6C5CE7',
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      totalCheckIns: (json['totalCheckIns'] as num?)?.toInt() ?? 0,
      onTimeCheckIns: (json['onTimeCheckIns'] as num?)?.toInt() ?? 0,
      lateCheckIns: (json['lateCheckIns'] as num?)?.toInt() ?? 0,
      punctualityRate: (json['punctualityRate'] as num?)?.toInt() ?? 0,
    );
  }
}
