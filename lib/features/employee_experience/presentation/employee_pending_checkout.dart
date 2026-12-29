import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_page.dart';

class EmployeePendingCheckout extends StatelessWidget {
  const EmployeePendingCheckout({
    required this.state,
    super.key,
    this.inline = false,
  });
  final FlexibleAttendanceState state;
  final bool inline;
  @override
  Widget build(BuildContext context) {
    final content = MotionEntry(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('Check-out saved offline'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(context.tr('Offline punches waiting to sync')),
                if (state.failure != null)
                  Text(context.tr(state.failure!.message)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: state.refreshing || state.loading
                      ? null
                      : () => context.read<FlexibleAttendanceCubit>().load(
                          refresh: true,
                        ),
                  icon: const Icon(Icons.sync),
                  label: Text(
                    context.tr(state.refreshing ? 'Updating…' : 'Refresh'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (inline) return content;
    return EmployeePage(
      title: 'Active attendance',
      child: ListView(padding: const EdgeInsets.all(20), children: [content]),
    );
  }
}
