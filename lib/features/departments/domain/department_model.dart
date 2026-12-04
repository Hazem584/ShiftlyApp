class DepartmentModel {
  const DepartmentModel({
    required this.id,
    required this.workspaceId,
    required this.name,
    this.description,
    this.joinCode,
    this.leaderMembershipId,
    this.leaderName,
    this.memberCount = 0,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String? description;
  final String? joinCode;
  final String? leaderMembershipId;
  final String? leaderName;
  final int memberCount;

  factory DepartmentModel.fromJson(Map<String, Object?> json) {
    final leader = json['leader'];
    String? leaderName;
    if (leader is Map && leader['profile'] is Map) {
      final profile = leader['profile'] as Map;
      if (profile['fullName'] is String) {
        leaderName = profile['fullName'] as String;
      }
    }
    final count = json['_count'];
    final members = count is Map && count['members'] is int
        ? count['members'] as int
        : (json['memberCount'] is int ? json['memberCount'] as int : 0);
    return DepartmentModel(
      id: (json['id'] as String?) ?? '',
      workspaceId: (json['workspaceId'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      joinCode: json['joinCode'] as String?,
      leaderMembershipId: json['leaderMembershipId'] as String?,
      leaderName: leaderName,
      memberCount: members,
    );
  }
}
