import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/rbac/domain/entities/evaluated_access.dart';

import '../cubit/rbac_access_cubit.dart';

extension RbacAccessContext on BuildContext {
  EvaluatedAccess? get rbacAccess {
    try {
      return watch<RbacAccessCubit?>()?.state.access;
    } catch (_) {
      return null;
    }
  }

  bool can(String permission, {bool fallbackManager = false}) {
    final access = rbacAccess;
    if (access != null) return access.can(permission);
    return fallbackManager;
  }
}
