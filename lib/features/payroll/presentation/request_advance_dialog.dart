import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

class RequestAdvanceDialog extends StatefulWidget {
  const RequestAdvanceDialog({
    required this.workspaceId,
    required this.currency,
    super.key,
  });

  final String workspaceId;
  final String currency;

  @override
  State<RequestAdvanceDialog> createState() => _RequestAdvanceDialogState();
}

class _RequestAdvanceDialogState extends State<RequestAdvanceDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text.trim());
    final reason = _reason.text.trim();
    if (amount == null || amount <= 0 || reason.isEmpty) {
      setState(() => _error = 'Enter a valid amount and reason.');
      return;
    }
    if (!getIt.isRegistered<PayrollRepository>()) return;
    setState(() => (_saving = true, _error = null));
    try {
      await getIt<PayrollRepository>().requestAdvance(
        widget.workspaceId,
        amount: amount,
        reason: reason,
      );
      if (!mounted) return;
      context.read<DashboardCubit?>()?.invalidate();
      ToastService.success(context, message: 'Advance request sent.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (_saving = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Request salary advance')),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _amount,
            enabled: !_saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '${context.tr('Amount')} (${widget.currency})',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reason,
            enabled: !_saving,
            maxLines: 2,
            maxLength: 500,
            decoration: InputDecoration(labelText: context.tr('Reason')),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              context.tr(_error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context, false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        key: const Key('submit-advance-request'),
        onPressed: _saving ? null : _submit,
        child: Text(context.tr(_saving ? 'Saving…' : 'Send request')),
      ),
    ],
  );
}
