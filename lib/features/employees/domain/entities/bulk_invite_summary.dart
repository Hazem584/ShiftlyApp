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
