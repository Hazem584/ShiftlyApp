import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_qr_code.dart';

List<Widget> inviteCodePanel(
  BuildContext context,
  String code,
  String joinUrl,
  bool rotating,
  VoidCallback onCopy,
) {
  final palette = AppPalette.of(context);
  final theme = Theme.of(context);
  return [
    Text(
      context.tr('Quick team invite'),
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 6),
    Text(
      context.tr(
        'Share this QR code or WhatsApp link so employees join immediately.',
      ),
      style: theme.textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 20),
    Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: rotating ? 0.35 : 1.0,
          child: WorkspaceQrCode(key: ValueKey(code), data: joinUrl, size: 196),
        ),
        if (rotating) const CircularProgressIndicator(),
      ],
    ),
    const SizedBox(height: 16),
    InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onCopy,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: palette.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.copy_rounded, size: 18),
          ],
        ),
      ),
    ),
  ];
}
