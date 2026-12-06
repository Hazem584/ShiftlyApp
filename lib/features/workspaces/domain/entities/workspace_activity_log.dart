class WorkspaceActivityLog {
  const WorkspaceActivityLog({
    required this.id,
    required this.action,
    required this.entityType,
    required this.summary,
    required this.createdAt,
    this.actorName,
    this.actorEmail,
  });

  final String id;
  final String action;
  final String entityType;
  final String summary;
  final String? actorName;
  final String? actorEmail;
  final DateTime createdAt;

  factory WorkspaceActivityLog.fromJson(Map<String, Object?> json) {
    return WorkspaceActivityLog(
      id: json['id']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      entityType: json['entityType']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      actorName: json['actorName']?.toString(),
      actorEmail: json['actorEmail']?.toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}
