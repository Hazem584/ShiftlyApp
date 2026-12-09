const List<(String, String)> kEmployeeDocumentTypes = [
  ('NATIONAL_ID', 'National ID'),
  ('CONTRACT', 'Employment contract'),
  ('HEALTH_CERT', 'Health certificate'),
  ('LICENSE', 'Driving / work license'),
  ('OTHER', 'Other document'),
];

class EmployeeDocument {
  const EmployeeDocument({
    required this.id,
    required this.workspaceId,
    required this.employeeMembershipId,
    required this.type,
    required this.title,
    required this.expiryStatus,
    this.documentNumber,
    this.expiresAt,
    this.notes,
    this.daysUntilExpiry,
    this.employeeName,
    this.fileName,
    this.fileMimeType,
    this.hasFile = false,
  });

  final String id;
  final String workspaceId;
  final String employeeMembershipId;
  final String type;
  final String title;
  final String expiryStatus; // NO_EXPIRY | VALID | EXPIRING_SOON | EXPIRED
  final String? documentNumber;
  final String? expiresAt;
  final String? notes;
  final int? daysUntilExpiry;
  final String? employeeName;
  final String? fileName;
  final String? fileMimeType;
  final bool hasFile;

  factory EmployeeDocument.fromJson(Map<String, Object?> json) =>
      EmployeeDocument(
        id: (json['id'] as String?) ?? '',
        workspaceId: (json['workspaceId'] as String?) ?? '',
        employeeMembershipId: (json['employeeMembershipId'] as String?) ?? '',
        type: (json['type'] as String?) ?? 'OTHER',
        title: (json['title'] as String?) ?? '',
        expiryStatus: (json['status'] as String?) ?? 'NO_EXPIRY',
        documentNumber: json['documentNumber'] as String?,
        expiresAt: json['expiresAt'] as String?,
        notes: json['notes'] as String?,
        daysUntilExpiry: (json['daysUntilExpiry'] as num?)?.toInt(),
        employeeName: json['employeeName'] as String?,
        fileName: json['fileName'] as String?,
        fileMimeType: json['fileMimeType'] as String?,
        hasFile: json['hasFile'] == true,
      );
}
