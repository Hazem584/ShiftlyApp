import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'rule_editor_state.dart';
import 'rule_fields.dart';
import 'rule_options.dart';

Widget ruleBody(BuildContext ctx, RuleEditorState s, PayData data) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: [
    Row(
      children: [
        Expanded(
          child: Text(
            ctx.tr('Salary and work policy'),
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
        ),
        const CloseButton(),
      ],
    ),
    if (payRows(data['templates']).isNotEmpty)
      Wrap(
        spacing: 8,
        children: [
          for (final t in payRows(data['templates']))
            ActionChip(
              label: Text(t['reference']),
              onPressed: () {
                s.apply(t['data']);
                s.update();
              },
            ),
        ],
      ),
    dateField(ctx, 'Effective from', s.effective, (v) {
      s.effective = v;
      s.update();
    }),
    if (s.rule['until'] != null)
      TextButton(
        onPressed: () {
          s.rule.remove('until');
          s.update();
        },
        child: Text(ctx.tr('Clear end date')),
      ),
    dateField(ctx, 'Last working day (optional)', s.rule['until'] ?? '', (v) {
      s.rule['until'] = v;
      s.update();
    }),
    Column(
      key: ValueKey(s.version),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: ruleOptions(ctx, s.rule, s.sample, s.update),
    ),
    TextFormField(
      decoration: InputDecoration(labelText: ctx.tr('Why set this wage?')),
      maxLength: 240,
      onChanged: (v) => s.reason = v,
      validator: (v) => v!.trim().isEmpty ? ctx.tr('Required') : null,
    ),
    TextFormField(
      decoration: InputDecoration(
        labelText: ctx.tr('Save as template (optional)'),
      ),
      maxLength: 60,
      onChanged: (v) => s.template = v,
    ),
    if (s.error != null)
      Text(
        ctx.tr(s.error!),
        style: TextStyle(color: Theme.of(ctx).colorScheme.error),
      ),
    FilledButton(
      onPressed: s.save,
      child: Text('${ctx.tr("Save")} (${s.count})'),
    ),
    ExpansionTile(
      title: Text(ctx.tr('Wage history')),
      children: [
        for (final row in payRows(data['changes']))
          ListTile(
            title: Text("${row['reference']} • ${row['data']['rule']['rate']}"),
            subtitle: Text("${row['data']['reason']}\n${row['actor']}"),
          ),
      ],
    ),
  ],
);
