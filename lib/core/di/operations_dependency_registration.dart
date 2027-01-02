import 'package:get_it/get_it.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/chat/data/cache/chat_cache_database.dart';
import 'package:shiftly/features/chat/data/cache/chat_group_cache.dart';
import 'package:shiftly/features/chat/data/cache/chat_media_cache.dart';
import 'package:shiftly/features/chat/data/cache/chat_message_cache.dart';
import 'package:shiftly/features/chat/data/chat_image_gallery.dart';
import 'package:shiftly/features/chat/data/outbox/chat_outbox_storage.dart';
import 'package:shiftly/features/chat/presentation/cubit/chat_groups_cubit.dart';
import 'package:shiftly/features/dashboard/data/api_dashboard_repository.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/employees/presentation/cubit/employee_details_cubit.dart';
import 'package:shiftly/features/field_tracking/data/api_field_tracking_repository.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';
import 'package:shiftly/features/fixed_shifts/data/api_fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/data/api_schedule_exception_repository.dart';
import 'package:shiftly/features/fixed_shifts/data/api_work_location_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/extra_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/schedule_exception_repository.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:shiftly/features/payroll/data/api_payroll_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/profile/data/api_profile_repository.dart';
import 'package:shiftly/features/profile/data/profile_image_picker.dart';
import 'package:shiftly/features/profile/domain/repositories/profile_repository.dart';
import 'package:shiftly/features/salary_expenses/data/api_salary_expenses_repository.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expenses_repository.dart';

void registerOperationsAndFactoryDependencies(GetIt t) {
  t
    ..registerLazySingleton<DashboardRepository>(
      () => ApiDashboardRepository(t()),
    )
    ..registerLazySingleton<FieldTrackingRepository>(
      () => ApiFieldTrackingRepository(t()),
    )
    ..registerLazySingleton<FixedShiftRepository>(
      () => ApiFixedShiftRepository(
        t(),
        t(),
        memberKey: (workspaceId) {
          final state = t<SessionCoordinator>().state;
          final member = state.activeMembership;
          final user = state.currentUser;
          if (member == null ||
              member.workspace.id != workspaceId ||
              user == null) {
            return null;
          }
          return '${user.id}_${member.workspace.id}_${member.id}';
        },
      ),
    )
    ..registerLazySingleton<ExtraShiftRepository>(
      () => t<FixedShiftRepository>() as ExtraShiftRepository,
    )
    ..registerLazySingleton<ScheduleExceptionRepository>(
      () => ApiScheduleExceptionRepository(t()),
    )
    ..registerLazySingleton<WorkLocationRepository>(
      () => ApiWorkLocationRepository(t()),
    )
    ..registerLazySingleton<PayrollRepository>(() => ApiPayrollRepository(t()))
    ..registerLazySingleton<SalaryExpensesRepository>(
      () => ApiSalaryExpensesRepository(t()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ApiProfileRepository(
        t(),
        () => t<SessionCoordinator>().state.activeMembership,
        currentUser: () => t<SessionCoordinator>().state.currentUser,
      ),
    )
    ..registerLazySingleton<ProfileImagePicker>(DeviceProfileImagePicker.new)
    ..registerFactory<DashboardCubit>(() => DashboardCubit(t()))
    ..registerFactory<NotificationsCubit>(() => NotificationsCubit(t()))
    ..registerFactory<ChatGroupsCubit>(
      () => ChatGroupsCubit(
        t(),
        messageCache: t<ChatMessageCache>(),
        realtime: t(),
        groupCache: ChatGroupCache(t<ChatCacheDatabase>()),
        outbox: t<ChatOutboxStorage>(),
        mediaCache: t<ChatMediaCache>(),
        gallery: ChatImageGallery(),
      ),
    )
    ..registerFactory<ManagerTemplatesCubit>(() => ManagerTemplatesCubit(t()))
    ..registerFactory<WorkPatternCubit>(() => WorkPatternCubit(t()))
    ..registerFactory<EmployeeDetailsCubit>(() => EmployeeDetailsCubit(t()));
}
