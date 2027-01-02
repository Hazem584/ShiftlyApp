import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

import 'manager_copilot_messages.dart';
import 'manager_copilot_sheet.dart';

class ManagerCopilotSheetState extends State<ManagerCopilotSheet> {
  final _controller = TextEditingController();
  final _messages = <({bool user, String text, CopilotReply? reply})>[];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _loading) return;
    _controller.clear();
    final prior = [for (final m in _messages) (user: m.user, text: m.text)];
    final locale = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    setState(() {
      _messages.add((user: true, text: text, reply: null));
      _loading = true;
      _error = null;
    });
    try {
      final reply = await context.read<DashboardRepository>().askCopilot(
        widget.workspaceId,
        text,
        locale: locale == 'ar' ? 'ar' : 'en',
        history: prior.length > 6 ? prior.sublist(prior.length - 6) : prior,
      );
      if (!mounted) return;
      setState(() {
        _messages.add((user: false, text: reply.answer, reply: reply));
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.tr('Could not load answer. Please try again.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: SizedBox(
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('AI Operations Copilot'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Expanded(child: buildCopilotMessages(context, _messages, _send)),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            buildCopilotInputRow(context, _controller, _loading, _send),
          ],
        ),
      ),
    );
  }
}
