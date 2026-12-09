class PayrollPeriodLock {
  const PayrollPeriodLock({
    required this.year,
    required this.month,
    required this.lockedAt,
    required this.notifiedCount,
    this.lockedByName,
    this.note,
  });

  final int year;
  final int month;
  final DateTime lockedAt;
  final int notifiedCount;
  final String? lockedByName;
  final String? note;

  String get key => '$year-${month.toString().padLeft(2, '0')}';

  factory PayrollPeriodLock.fromJson(Map<String, Object?> json) =>
      PayrollPeriodLock(
        year: (json['year'] as num?)?.toInt() ?? 0,
        month: (json['month'] as num?)?.toInt() ?? 0,
        lockedAt:
            DateTime.tryParse(json['lockedAt']?.toString() ?? '') ??
            DateTime.now().toUtc(),
        notifiedCount: (json['notifiedCount'] as num?)?.toInt() ?? 0,
        lockedByName: json['lockedByName']?.toString(),
        note: json['note']?.toString(),
      );
}
