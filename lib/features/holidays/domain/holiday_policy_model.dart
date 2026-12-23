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
