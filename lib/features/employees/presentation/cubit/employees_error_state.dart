import 'package:shiftly/features/employees/presentation/cubit/employees_state.dart';

final class EmployeesError extends EmployeesState {
  const EmployeesError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
