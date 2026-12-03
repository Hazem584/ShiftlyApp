import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/organization/domain/organization_command.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';

import 'organization_entries_cubit.dart';

class OrganizationActionDialog extends StatefulWidget {
  const OrganizationActionDialog({
    required this.cubit,
    required this.section,
    required this.person,
    super.key,
  });
  final OrganizationEntriesCubit cubit;
  final String section;
  final OrganizationPerson person;
  @override
  State<OrganizationActionDialog> createState() =>
      _OrganizationActionDialogState();
}

class _OrganizationActionDialogState extends State<OrganizationActionDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  final _amount = TextEditingController(),
      _date = TextEditingController(),
      _reason = TextEditingController();
  late final Future<ApiResult<List<OrganizationTemplate>>> _templates;
  final _weekdays = <int>{};
  String? _template;
  late String _status;
  String _kind = 'BONUS';
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.person.jobTitle);
    _status = widget.person.status == 'SUSPENDED' ? 'SUSPENDED' : 'ACTIVE';
    _templates = widget.section == 'schedules'
        ? widget.cubit.templates()
        : Future.value(const ApiSuccess([]));
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _date.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    if (widget.section == 'schedules' &&
        (_template == null || _weekdays.isEmpty)) {
      setState(() => _error = 'Choose a template and working days');
      return;
    }
    setState(() => _busy = true);
    final command = switch (widget.section) {
      'profile' => OrganizationEmployeeChange(
        jobTitle: _title.text.trim(),
        status: _status,
      ),
      'payroll' => OrganizationPayrollAdjustment(
        kind: _kind,
        amount: double.parse(_amount.text),
        effectiveDate: _date.text.trim(),
        reason: _reason.text.trim(),
      ),
      _ => OrganizationScheduleAssignment(
        templateId: _template!,
        weekdays: _weekdays.toList()..sort(),
        effectiveDate: _date.text.trim(),
      ),
    };
    final result = await widget.cubit.submit(command);
    if (!mounted) return;
    if (result case ApiFailure(:final failure)) {
      setState(() {
        _busy = false;
        _error =
            '${failure.message}${failure.requestId == null ? '' : ' · ${failure.requestId}'}';
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(
        context.tr(switch (widget.section) {
          'profile' => 'Edit employee',
          'payroll' => 'Create payroll adjustment',
          _ => 'Assign shift template',
        }),
      ),
      scrollable: true,
      content: SizedBox(
        width: 480,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.person.name),
              const SizedBox(height: 16),
              if (widget.section == 'profile') ...[
                TextFormField(
                  controller: _title,
                  enabled: !_busy,
                  maxLength: 120,
                  decoration: InputDecoration(
                    labelText: context.tr('Job title'),
                  ),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? context.tr('Name is required')
                      : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(labelText: context.tr('Status')),
                  items: [
                    for (final value in ['ACTIVE', 'SUSPENDED'])
                      DropdownMenuItem(
                        value: value,
                        child: Text(context.tr(value)),
                      ),
                  ],
                  onChanged: _busy ? null : (v) => setState(() => _status = v!),
                ),
              ],
              if (widget.section == 'payroll') ...[
                DropdownButtonFormField<String>(
                  initialValue: _kind,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: context.tr('Kind')),
                  items: [
                    for (final kind in ['ADVANCE', 'BONUS', 'PENALTY'])
                      DropdownMenuItem(
                        value: kind,
                        child: Text(context.tr(kind)),
                      ),
                  ],
                  onChanged: _busy ? null : (v) => setState(() => _kind = v!),
                ),
                TextFormField(
                  controller: _amount,
                  enabled: !_busy,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: context.tr('Amount')),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    return n == null || !n.isFinite || n < 1 || n > 10000000
                        ? context.tr('Enter a valid amount')
                        : null;
                  },
                ),
                TextFormField(
                  controller: _reason,
                  enabled: !_busy,
                  maxLength: 500,
                  decoration: InputDecoration(labelText: context.tr('Reason')),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? context.tr('Please add a reason.')
                      : null,
                ),
              ],
              if (widget.section == 'schedules') ...[
                FutureBuilder<ApiResult<List<OrganizationTemplate>>>(
                  future: _templates,
                  builder: (context, state) {
                    if (!state.hasData) return const LinearProgressIndicator();
                    if (state.data case ApiFailure(:final failure)) {
                      return Text(context.tr(failure.message));
                    }
                    final values =
                        (state.data! as ApiSuccess<List<OrganizationTemplate>>)
                            .value;
                    return DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.tr('Shift template'),
                      ),
                      items: [
                        for (final t in values)
                          DropdownMenuItem(
                            value: t.id,
                            child: Text(
                              t.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _template = v),
                    );
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var day = 0; day < 7; day++)
                      FilterChip(
                        label: Text(
                          context.tr(
                            [
                              'Sunday',
                              'Monday',
                              'Tuesday',
                              'Wednesday',
                              'Thursday',
                              'Friday',
                              'Saturday',
                            ][day],
                          ),
                        ),
                        selected: _weekdays.contains(day),
                        onSelected: _busy
                            ? null
                            : (v) => setState(
                                () => v
                                    ? _weekdays.add(day)
                                    : _weekdays.remove(day),
                              ),
                      ),
                  ],
                ),
              ],
              if (widget.section != 'profile')
                TextFormField(
                  controller: _date,
                  enabled: !_busy,
                  decoration: InputDecoration(
                    labelText: context.tr('Effective date (YYYY-MM-DD)'),
                  ),
                  validator: (v) =>
                      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v?.trim() ?? '')
                      ? null
                      : context.tr('Enter a valid date'),
                ),
              if (_error != null)
                Text(
                  context.tr(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(context.tr('Confirm')),
        ),
      ],
    ),
  );
}
