import '../domain/team_data.dart';

class TeamState {
  const TeamState({
    this.allowed = false,
    this.manage = false,
    this.busy = false,
    this.failed = false,
    this.team,
    this.unit,
  });
  final bool allowed, manage, busy, failed;
  final String? unit;
  final TeamData? team;
  TeamState working() => TeamState(
    allowed: allowed,
    manage: manage,
    busy: true,
    unit: unit,
    team: team,
  );
}
