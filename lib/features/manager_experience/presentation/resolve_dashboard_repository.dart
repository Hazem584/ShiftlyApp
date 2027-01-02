import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';

DashboardRepository? resolveDashboardRepository(BuildContext context) {
  try {
    return context.read<DashboardRepository>();
  } catch (_) {
    try {
      return context.read<DashboardCubit>().repository;
    } catch (_) {
      return null;
    }
  }
}
