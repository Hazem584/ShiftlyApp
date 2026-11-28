import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/shift_templates_formatters.dart';

class ManagerTemplateDetails extends StatelessWidget {
  const ManagerTemplateDetails({
    required this.template,
    required this.onEdit,
    required this.onArchive,
    super.key,
  });
  final ShiftTemplate template;
  final VoidCallback onEdit, onArchive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final start = shiftTemplatesScreenTod(template.startMinute).format(context);
    final end = shiftTemplatesScreenTod(template.endMinute).format(context);
    final rows = [
      ('Grace minutes', '${template.graceMinutes} min'),
      ('Break minutes', '${template.breakMinutes} min'),
      ('Early check-in minutes', '${template.allowedEarlyCheckInMinutes} min'),
      ('Late check-in minutes', '${template.allowedLateCheckInMinutes} min'),
      ('Minimum work minutes', '${template.minimumWorkMinutes} min'),
    ];
    void closeAndRun(VoidCallback fn) {
      Navigator.pop(context);
      fn();
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BackButton(onPressed: () => Navigator.pop(context)),
                Expanded(
                  child: Text(
                    template.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            if (template.description != null &&
                template.description!.trim().isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(template.description!),
              ),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.schedule_outlined, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$start – $end · ${context.tr(template.overnight ? 'Ends the following day' : 'Same-day shift')}${template.workLocationName == null ? '' : ' · ${template.workLocationName}'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final r in rows)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text('${context.tr(r.$1)}: ${r.$2}'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (template.active)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => closeAndRun(onArchive),
                      icon: const Icon(Icons.archive_outlined),
                      label: Text(context.tr('Archive template')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => closeAndRun(onEdit),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(context.tr('Edit template')),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
