import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class OrganizationReasonDialog extends StatefulWidget {
  const OrganizationReasonDialog({super.key});
  @override
  State<OrganizationReasonDialog> createState() =>
      _OrganizationReasonDialogState();
}

class _OrganizationReasonDialogState extends State<OrganizationReasonDialog> {
  final _controller = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Reason')),
    scrollable: true,
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _controller,
        minLines: 2,
        maxLines: 5,
        maxLength: 500,
        validator: (v) => (v?.trim().length ?? 0) < 3
            ? context.tr('Please add a reason.')
            : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: Text(context.tr('Reject')),
      ),
    ],
  );
}
