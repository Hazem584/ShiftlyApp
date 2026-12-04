enum WorkspaceRole {
  manager,
  hr,
  teamLeader,
  employee,
  unknown;

  bool get isLeadership =>
      this == manager || this == hr || this == teamLeader;

  String get apiValue => switch (this) {
    manager => 'MANAGER',
    hr => 'HR',
    teamLeader => 'TEAM_LEADER',
    employee => 'EMPLOYEE',
    unknown => 'UNKNOWN',
  };

  String get labelKey => switch (this) {
    manager => 'Manager',
    hr => 'HR',
    teamLeader => 'Team Leader',
    employee => 'Employee',
    unknown => 'Unknown',
  };

  static WorkspaceRole parse(Object? value) => switch (value) {
    'MANAGER' => manager,
    'HR' => hr,
    'TEAM_LEADER' => teamLeader,
    'EMPLOYEE' => employee,
    _ => unknown,
  };
}
