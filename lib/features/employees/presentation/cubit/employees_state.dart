import 'package:equatable/equatable.dart';

export 'employees_base_state.dart';
export 'employees_error_state.dart';
export 'employees_loaded_state.dart';
export 'employees_loading_state.dart';

abstract class EmployeesState extends Equatable {
  const EmployeesState();
  @override
  List<Object?> get props => [];
}
