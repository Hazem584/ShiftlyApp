class AccountDeletionPreview {
  const AccountDeletionPreview({
    required this.confirmation,
    required this.fingerprint,
    required this.ownedWorkspacesCount,
    required this.storageObjects,
    required this.canDelete,
  });

  final String confirmation;
  final String fingerprint;
  final int ownedWorkspacesCount;
  final int storageObjects;
  final bool canDelete;

  factory AccountDeletionPreview.fromJson(Map<String, Object?> json) {
    final owned = json['ownedWorkspaces'];
    return AccountDeletionPreview(
      confirmation: json['confirmation']?.toString() ?? '',
      fingerprint: json['fingerprint']?.toString() ?? '',
      ownedWorkspacesCount: owned is List ? owned.length : 0,
      storageObjects: (json['storageObjects'] as num?)?.toInt() ?? 0,
      canDelete: json['canDelete'] == true,
    );
  }
}
