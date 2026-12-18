import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showEmployeeDocumentPreviewDialog(
  BuildContext context, {
  required String url,
}) => showDialog<void>(
  context: context,
  builder: (_) => EmployeeDocumentPreviewDialog(url: url),
);

class EmployeeDocumentPreviewDialog extends StatelessWidget {
  const EmployeeDocumentPreviewDialog({required this.url, super.key});

  final String url;

  bool get _isPdf =>
      (Uri.tryParse(url)?.path.toLowerCase().endsWith('.pdf')) ?? false;

  Future<void> _openExternal() => launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );

  Widget _fallbackBox(BuildContext context, IconData icon, Color color) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 52, color: color),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _openExternal,
          icon: const Icon(Icons.open_in_new_rounded),
          label: Text(context.tr('Open')),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Preview file'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Open'),
                    onPressed: _openExternal,
                    icon: const Icon(Icons.open_in_new_rounded),
                  ),
                  IconButton(
                    tooltip: context.tr('Close'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: _isPdf
                  ? _fallbackBox(context, Icons.picture_as_pdf_rounded, colors.primary)
                  : InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4,
                      child: Image.network(
                        url,
                        fit: BoxFit.contain,
                        loadingBuilder: (_, child, p) => p == null
                            ? child
                            : const Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
                        errorBuilder: (_, _, _) =>
                            _fallbackBox(context, Icons.broken_image_outlined, colors.error),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
