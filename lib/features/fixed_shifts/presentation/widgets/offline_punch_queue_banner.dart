import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

class OfflinePunchQueueBanner extends StatefulWidget {
  const OfflinePunchQueueBanner({super.key});

  @override
  State<OfflinePunchQueueBanner> createState() =>
      _OfflinePunchQueueBannerState();
}

class _OfflinePunchQueueBannerState extends State<OfflinePunchQueueBanner> {
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _refreshCount();
  }

  Future<void> _refreshCount() async {
    final session = context.read<SessionCoordinator?>()?.state;
    final userId = session?.currentUser?.id;
    final wsId = session?.activeMembership?.workspace.id;
    if (userId == null || wsId == null || !getIt.isRegistered<OfflinePunchStore>()) return;
    final items = await getIt<OfflinePunchStore>().listForScope(userId, wsId);
    if (mounted) setState(() => _pendingCount = items.length);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlexibleAttendanceCubit, FlexibleAttendanceState>(
      listener: (_, _) => _refreshCount(),
      child: _pendingCount == 0
          ? const SizedBox.shrink()
          : Card(
              key: const Key('offline-punch-queue-banner'),
              margin: const EdgeInsets.only(bottom: 14),
              color: Colors.amber.withValues(alpha: 0.14),
              child: ListTile(
                leading: Icon(
                  Icons.cloud_off_outlined,
                  color: Colors.amber.shade900,
                ),
                title: Text(
                  context.tr('Offline punches waiting to sync'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('$_pendingCount'),
                trailing: TextButton(
                  onPressed: () =>
                      context.read<FlexibleAttendanceCubit>().load(refresh: true),
                  child: Text(context.tr('Sync now')),
                ),
              ),
            ),
    );
  }
}
