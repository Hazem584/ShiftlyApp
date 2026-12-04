enum EmployeeRole {
  employee,
  teamLeader,
  hr,
  manager,
  unknown;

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
}
