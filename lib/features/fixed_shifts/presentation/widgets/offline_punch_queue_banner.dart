import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

class OfflinePunchQueueBanner extends StatelessWidget {
  const OfflinePunchQueueBanner({required this.state, super.key});
  final FlexibleAttendanceState state;

  @override
  Widget build(BuildContext context) {
    if (state.offlinePending == 0 && state.offlineRejected == 0) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const Key('offline-punch-queue-banner'),
      color: colors.surfaceContainer,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.offlinePending > 0) ...[
              Text(
                context.tr('Offline punches waiting to sync'),
                style: TextStyle(color: colors.onSurface),
              ),
              TextButton(
                onPressed: state.refreshing
                    ? null
                    : () => context.read<FlexibleAttendanceCubit>().load(
                        refresh: true,
                      ),
                child: Text(context.tr('Sync now')),
              ),
            ],
            if (state.offlineRejected > 0) ...[
              Text(
                context.tr(
                  'An offline punch was rejected. Request an attendance correction.',
                ),
                style: TextStyle(color: colors.onSurface),
              ),
              TextButton(
                onPressed: state.refreshing
                    ? null
                    : () => context
                        .read<FlexibleAttendanceCubit>()
                        .dismissRejectedOfflinePunches(),
                child: Text(context.tr('Dismiss')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
