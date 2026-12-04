import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class RoleScopeCard extends StatelessWidget {
  const RoleScopeCard({
    required this.scope,
    required this.locked,
    required this.onChanged,
    super.key,
  });

  final String scope;
  final bool locked;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Visibility scope'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: scope,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: 'ALL',
                  child: Text(context.tr('All company')),
                ),
                DropdownMenuItem(
                  value: 'DEPARTMENT',
                  child: Text(context.tr('Department only')),
                ),
                DropdownMenuItem(
                  value: 'SELF',
                  child: Text(context.tr('Self only')),
                ),
              ],
              onChanged: locked
                  ? null
                  : (val) {
                      if (val != null) onChanged(val);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
