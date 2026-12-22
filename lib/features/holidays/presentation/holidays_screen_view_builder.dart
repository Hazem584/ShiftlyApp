import 'package:flutter/material.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';

import 'holidays_screen_actions.dart';
import 'widgets/holidays_page_content.dart';

Widget buildHolidaysScreenContent({
  required BuildContext context,
  required bool isManager,
  required bool loading,
  required bool busy,
  required String? error,
  required HolidayPolicyModel policy,
  required List<PublicHolidayModel> holidays,
  required String? Function() workspaceId,
  required Future<void> Function() onRefresh,
  required ValueChanged<HolidayPolicyModel> onChanged,
  required Future<void> Function(
    Future<void> Function(String, HolidaysRepository),
    String,
  )
  run,
}) {
  return HolidaysPageContent(
    isManager: isManager,
    loading: loading,
    busy: busy,
    error: error,
    policy: policy,
    holidays: holidays,
    onRefresh: onRefresh,
    onCreate: () => createHolidayFlow(
      context: context,
      workspaceId: workspaceId(),
      currentWorkspaceId: workspaceId,
      policy: policy,
      run: run,
    ),
    onChanged: onChanged,
    onSave: () =>
        run((i, r) => r.updatePolicy(i, policy), 'Holiday policy updated.'),
    onImport: () => run(
      (i, r) => r.importPresets(i, countryCode: policy.countryCode),
      'Official holidays imported.',
    ),
    onDelete: (h) => run((i, r) => r.remove(i, h.id), 'Holiday deleted.'),
  );
}
