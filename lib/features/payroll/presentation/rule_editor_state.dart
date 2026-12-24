import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/rate_simulation.dart';
import 'book_cubit.dart';
import 'rule_editor.dart';
import 'rule_editor_body.dart';

class RuleEditorState extends State<RuleEditor> {
  int get count => widget.ids.length;
  final form = GlobalKey<FormState>();
  late var effective = widget.date;
  late var rule = defaultRule(effective);
  final sample = <String, dynamic>{
    'days': 30,
    'worked': 480,
    'extraDays': 20,
    'extraMinutes': 60,
    'deduct': 0.0,
  };
  var reason = '', template = '', saving = false, version = 0;
  String? error;
  late var history = read();
  Future<PayData> read() async {
    final data = await widget.repo.read(
      widget.ws,
      '/history/${widget.ids.first}',
    );
    final change = payRows(data['changes']).firstOrNull;
    if (change != null && widget.ids.length == 1) apply(change['data']['rule']);
    return data;
  }

  void apply(PayData data) {
    rule = {...data, 'weekdays': List<int>.from(data['weekdays'])};
    sample['worked'] = rule['minutes'];
    version++;
  }

  void update() => setState(() {});
  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      if (rule['unit'] == 'hourly') rule['partial'] = 'actual';
      await widget.repo.write(widget.ws, 'rules', {
        'ids': widget.ids,
        'rule': rule,
        'effective': effective,
        'reason': reason,
        'template': template,
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = ApiErrorParser.parse(e).message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FutureBuilder(
      future: history,
      builder: (ctx, s) {
        if (s.hasError) {
          return TextButton(
            onPressed: () => setState(() => history = read()),
            child: Text(ctx.tr('Retry')),
          );
        }
        if (!s.hasData) return const LinearProgressIndicator();
        return PopScope(
          canPop: !saving,
          child: AbsorbPointer(
            absorbing: saving,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: ruleBody(ctx, this, s.data!),
              ),
            ),
          ),
        );
      },
    ),
  );
}
