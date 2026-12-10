import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/industry_template.dart';

class IndustryTemplateSheet extends StatelessWidget {
  const IndustryTemplateSheet({
    required this.templates,
    required this.onSelect,
    super.key,
  });

  final List<IndustryTemplate> templates;
  final ValueChanged<IndustryTemplate> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Choose industry template'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...templates.map(
              (template) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome),
                  title: Text(template.name),
                  subtitle: Text(
                    '${template.description} (${template.departmentCount} ${context.tr('departments')})',
                  ),
                  onTap: () => onSelect(template),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
