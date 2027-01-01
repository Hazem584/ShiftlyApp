import 'labor_radar_alert.dart';

class LaborRadarData {
  const LaborRadarData({
    required this.currency,
    required this.todayLaborCost,
    required this.activeHeadcount,
    required this.todayOvertimeMinutes,
    required this.todayOvertimeCost,
    required this.thisWeekCost,
    required this.lastWeekCost,
    this.weekDeltaPercent,
    this.overtimeAlerts = const [],
  });

  final String currency;
  final double todayLaborCost;
  final int activeHeadcount;
  final int todayOvertimeMinutes;
  final double todayOvertimeCost;
  final double thisWeekCost;
  final double lastWeekCost;
  final double? weekDeltaPercent;
  final List<LaborRadarAlert> overtimeAlerts;

  factory LaborRadarData.fromJson(Map<String, Object?> json) {
    final rawAlerts = json['overtimeAlerts'];
    final alerts = rawAlerts is List
        ? rawAlerts
              .whereType<Map<Object?, Object?>>()
              .map(
                (item) => LaborRadarAlert.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList(growable: false)
        : const <LaborRadarAlert>[];
    return LaborRadarData(
      currency: (json['currency'] ?? 'EGP').toString(),
      todayLaborCost: (json['todayLaborCost'] as num?)?.toDouble() ?? 0,
      activeHeadcount: (json['activeHeadcount'] as num?)?.toInt() ?? 0,
      todayOvertimeMinutes:
          (json['todayOvertimeMinutes'] as num?)?.toInt() ?? 0,
      todayOvertimeCost: (json['todayOvertimeCost'] as num?)?.toDouble() ?? 0,
      thisWeekCost: (json['thisWeekCost'] as num?)?.toDouble() ?? 0,
      lastWeekCost: (json['lastWeekCost'] as num?)?.toDouble() ?? 0,
      weekDeltaPercent: (json['weekDeltaPercent'] as num?)?.toDouble(),
      overtimeAlerts: alerts,
    );
  }
}
