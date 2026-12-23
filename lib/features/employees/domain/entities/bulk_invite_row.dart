export 'bulk_invite_summary.dart';

class BulkInviteRow {
  const BulkInviteRow({required this.email, this.jobTitle, this.baseSalary});

  final String email;
  final String? jobTitle;
  final double? baseSalary;

  Map<String, Object?> toJson() => {
    'email': email,
    if (jobTitle != null && jobTitle!.isNotEmpty) 'jobTitle': jobTitle,
    if (baseSalary != null) 'baseSalary': baseSalary,
  };
}
