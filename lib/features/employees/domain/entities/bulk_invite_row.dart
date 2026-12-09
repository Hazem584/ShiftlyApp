class BulkInviteRow {
  const BulkInviteRow({
    required this.email,
    this.jobTitle,
    this.baseSalary,
  });

  final String email;
  final String? jobTitle;
  final double? baseSalary;

  Map<String, Object?> toJson() => {
    'email': email,
    if (jobTitle != null && jobTitle!.isNotEmpty) 'jobTitle': jobTitle,
    if (baseSalary != null) 'baseSalary': baseSalary,
  };
}

class BulkInviteSummary {
  const BulkInviteSummary({
    required this.invitedCount,
    required this.skippedCount,
  });

  final int invitedCount;
  final int skippedCount;

  factory BulkInviteSummary.fromJson(Map<String, Object?> json) =>
      BulkInviteSummary(
        invitedCount: (json['invitedCount'] as num?)?.toInt() ?? 0,
        skippedCount: (json['skippedCount'] as num?)?.toInt() ?? 0,
      );
}
