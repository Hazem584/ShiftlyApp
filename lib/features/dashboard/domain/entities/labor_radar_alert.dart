class LaborRadarAlert {
  const LaborRadarAlert({
    required this.membershipId,
    required this.fullName,
    required this.status,
    required this.minutesRemaining,
    required this.overtimeMinutesSoFar,
    required this.projectedExtraHourCost,
  });

  final String membershipId;
  final String fullName;
  final String status;
  final int minutesRemaining;
  final int overtimeMinutesSoFar;
  final double projectedExtraHourCost;

  bool get isInOvertime => status == 'IN_OVERTIME';

  factory LaborRadarAlert.fromJson(Map<String, Object?> json) =>
      LaborRadarAlert(
        membershipId: (json['membershipId'] ?? '').toString(),
        fullName: (json['fullName'] ?? 'Employee').toString(),
        status: (json['status'] ?? 'APPROACHING').toString(),
        minutesRemaining: (json['minutesRemaining'] as num?)?.toInt() ?? 0,
        overtimeMinutesSoFar:
            (json['overtimeMinutesSoFar'] as num?)?.toInt() ?? 0,
        projectedExtraHourCost:
            (json['projectedExtraHourCost'] as num?)?.toDouble() ?? 0,
      );
}
