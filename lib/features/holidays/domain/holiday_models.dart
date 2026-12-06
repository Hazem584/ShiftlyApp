const List<(String, String)> kSupportedHolidayCountries = [
  ('EG', 'Egypt'),
  ('SA', 'Saudi Arabia'),
  ('AE', 'United Arab Emirates'),
  ('KW', 'Kuwait'),
  ('QA', 'Qatar'),
  ('BH', 'Bahrain'),
  ('OM', 'Oman'),
];

class HolidayPolicyModel {
  const HolidayPolicyModel({
    required this.countryCode,
    required this.holidayDefaultPaid,
    required this.holidayWorkMultiplier,
  });

  final String countryCode;
  final bool holidayDefaultPaid;
  final double holidayWorkMultiplier;

  HolidayPolicyModel copyWith({
    String? countryCode,
    bool? holidayDefaultPaid,
    double? holidayWorkMultiplier,
  }) => HolidayPolicyModel(
    countryCode: countryCode ?? this.countryCode,
    holidayDefaultPaid: holidayDefaultPaid ?? this.holidayDefaultPaid,
    holidayWorkMultiplier: holidayWorkMultiplier ?? this.holidayWorkMultiplier,
  );

  factory HolidayPolicyModel.fromJson(Map<String, Object?> json) =>
      HolidayPolicyModel(
        countryCode: (json['countryCode'] as String?) ?? 'EG',
        holidayDefaultPaid: (json['holidayDefaultPaid'] as bool?) ?? true,
        holidayWorkMultiplier:
            (json['holidayWorkMultiplier'] as num?)?.toDouble() ?? 2.0,
      );
}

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

class HolidaysOverviewModel {
  const HolidaysOverviewModel({required this.policy, required this.holidays});
  final HolidayPolicyModel policy;
  final List<PublicHolidayModel> holidays;

  factory HolidaysOverviewModel.fromJson(Map<String, Object?> json) {
    final policyRaw = json['policy'];
    final listRaw = json['holidays'];
    return HolidaysOverviewModel(
      policy: policyRaw is Map
          ? HolidayPolicyModel.fromJson(Map<String, Object?>.from(policyRaw))
          : const HolidayPolicyModel(
              countryCode: 'EG',
              holidayDefaultPaid: true,
              holidayWorkMultiplier: 2.0,
            ),
      holidays: listRaw is List
          ? listRaw
                .whereType<Map>()
                .map((m) => PublicHolidayModel.fromJson(Map<String, Object?>.from(m)))
                .toList(growable: false)
          : const [],
    );
  }
}
