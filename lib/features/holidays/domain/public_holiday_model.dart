class PublicHolidayModel {
  const PublicHolidayModel({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.date,
    required this.isPaid,
    required this.workPayMultiplier,
    this.countryCode,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String date;
  final String? countryCode;
  final bool isPaid;
  final double workPayMultiplier;

  factory PublicHolidayModel.fromJson(Map<String, Object?> json) =>
      PublicHolidayModel(
        id: (json['id'] as String?) ?? '',
        workspaceId: (json['workspaceId'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        date: (json['date'] as String?) ?? '',
        countryCode: json['countryCode'] as String?,
        isPaid: (json['isPaid'] as bool?) ?? true,
        workPayMultiplier:
            (json['workPayMultiplier'] as num?)?.toDouble() ?? 2.0,
      );
}
