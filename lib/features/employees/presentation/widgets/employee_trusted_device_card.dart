import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/surface_card.dart';

import 'reset_trusted_device_dialog.dart';

class EmployeeTrustedDeviceCard extends StatelessWidget {
  const EmployeeTrustedDeviceCard({
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    this.onResetConfirmed,
    super.key,
  });

  final Employee employee;
  final String workspaceId, membershipId;
  final Future<void> Function()? onResetConfirmed;

  @override
  Widget build(BuildContext context) {
    final label = employee.trustedDeviceName ?? context.tr('Trusted device');
    final boundAt = employee.trustedDeviceBoundAt;
    final locale = Localizations.localeOf(context).languageCode;
    return SurfaceCard(
      key: const Key('employee-trusted-device-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.phonelink_lock_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Trusted device'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Bound device: {device}').replaceAll('{device}', label),
          ),
          if (boundAt != null) ...[
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMd(locale).format(boundAt.toLocal()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const Key('reset-trusted-device'),
            onPressed: () => confirmResetTrustedDevice(
              context,
              workspaceId: workspaceId,
              membershipId: membershipId,
              onResetConfirmed: onResetConfirmed,
            ),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.tr('Reset trusted device')),
          ),
        ],
      ),
    );
  }
}
