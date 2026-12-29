import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/team_month_cubit.dart';

class WriteNote extends StatelessWidget {
  const WriteNote({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeamMonthCubit>();
    return FilledButton.tonalIcon(
      icon: const Icon(Icons.edit_note),
      label: Text(context.tr('Add a private note')),
      onPressed: () async {
        var text = '';
        bool saving = false, failed = false;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => StatefulBuilder(
            builder: (d, set) => PopScope(
              canPop: !saving,
              child: AlertDialog(
                title: Text(d.tr('Only you can see these notes')),
                content: TextField(
                  onChanged: (v) => text = v,
                  enabled: !saving,
                  maxLength: 600,
                  maxLines: 4,
                  decoration: InputDecoration(
                    errorText: failed ? d.tr('Could not save note') : null,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving ? null : () => Navigator.pop(d),
                    child: Text(d.tr('Cancel')),
                  ),
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (text.trim().isEmpty) return;
                            set(() => saving = true);
                            final ok = await cubit.save(text);
                            if (!d.mounted) return;
                            if (ok) {
                              Navigator.pop(d);
                            } else {
                              set(() {
                                saving = false;
                                failed = true;
                              });
                            }
                          },
                    child: Text(d.tr('Save')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
