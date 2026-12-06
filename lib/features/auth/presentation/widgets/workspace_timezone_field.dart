import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_timezone_options.dart';

class WorkspaceTimezoneField extends StatelessWidget {
  const WorkspaceTimezoneField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = buildTimezoneOptionsWithDetected(value);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return DropdownButtonFormField<String>(
      key: const Key('workspace-timezone'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: context.tr('Timezone'),
        helperText: context.tr(
          'Auto-detected from your device — change if needed',
        ),
      ),
      items: [
        for (final option in options)
          DropdownMenuItem<String>(
            value: option.iana,
            child: Text(
              isArabic ? option.labelAr : option.labelEn,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    );
  }
}
