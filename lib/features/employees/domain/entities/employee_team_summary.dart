import 'package:equatable/equatable.dart';

class EmployeeTeamSummary extends Equatable {
  const EmployeeTeamSummary({
    this.present = 0,
    this.late = 0,
    this.absent = 0,
    this.onShift = 0,
  });

  final int present;
  final int late;
  final int absent;
  final int onShift;

  @override
  List<Object?> get props => [present, late, absent, onShift];
}
