import 'package:flutter/material.dart';

import 'book_cubit.dart';
import 'rule_editor_state.dart';

Future<bool?> editRule(
  BuildContext ctx,
  BookRepository repo,
  String ws,
  List<String> ids,
  String date,
) => showModalBottomSheet<bool>(
  context: ctx,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => RuleEditor(repo, ws, ids, date),
);

class RuleEditor extends StatefulWidget {
  const RuleEditor(this.repo, this.ws, this.ids, this.date, {super.key});
  final BookRepository repo;
  final String ws, date;
  final List<String> ids;
  @override
  State<RuleEditor> createState() => RuleEditorState();
}
