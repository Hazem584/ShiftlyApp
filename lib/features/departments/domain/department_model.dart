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
    var leaderName = json['leaderName'] as String?;
    if (leaderName == null && leader is Map) {
      if (leader['fullName'] is String) {
        leaderName = leader['fullName'] as String;
      } else if (leader['profile'] is Map &&
          (leader['profile'] as Map)['fullName'] is String) {
        leaderName = (leader['profile'] as Map)['fullName'] as String;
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
