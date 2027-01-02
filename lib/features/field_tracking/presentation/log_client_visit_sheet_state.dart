import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'log_client_visit_sheet.dart';
import 'log_client_visit_submit.dart';

class LogClientVisitSheetState extends State<LogClientVisitSheet> {
  final _clientController = TextEditingController();
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _clientController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final client = _clientController.text.trim();
    if (client.isEmpty) {
      setState(() => _error = context.tr('Enter client name'));
      return;
    }
    setState(() => (_submitting = true, _error = null));
    try {
      await submitClientVisit(
        context,
        attendanceId: widget.attendanceId,
        clientName: client,
        note: _noteController.text.trim(),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = context.tr('Could not log client visit. Try again.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Log client visit'),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('visit-client-name'),
            controller: _clientController,
            decoration: InputDecoration(labelText: context.tr('Client name')),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('visit-note'),
            controller: _noteController,
            decoration: InputDecoration(
              labelText: context.tr('Note (optional)'),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('submit-client-visit'),
            onPressed: _submitting ? null : _submit,
            icon: const Icon(Icons.pin_drop_outlined),
            label: Text(
              context.tr(_submitting ? 'Saving visit…' : 'Save visit'),
            ),
          ),
        ],
      ),
    );
  }
}
