import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/error/api_error_parser.dart';

import '../../domain/salary_expenses_repository.dart';
import 'salary_expenses_state.dart';

abstract class SalaryExpensesCubitBase extends Cubit<SalaryExpensesState> {
  SalaryExpensesCubitBase({
    required this.repository,
    required this.workspaceId,
    required int year,
    required int month,
    required double netPayable,
    required String currency,
  }) : super(
         SalaryExpensesState(
           year: year,
           month: month,
           netPayable: netPayable,
           currency: currency,
         ),
       );

  final SalaryExpensesRepository repository;
  final String workspaceId;

  Future<void> mutate(Future<void> Function() action) async {
    emit(state.copyWith(busy: true, clearError: true, clearNotice: true));
    try {
      await action();
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(busy: false, error: ApiErrorParser.parse(e).message),
        );
      }
    }
  }
}
