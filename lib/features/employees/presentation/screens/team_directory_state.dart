import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';

import '../../domain/repositories/team_tools.dart';
import '../../domain/team_directory.dart';
import 'team_directory.dart';
import 'team_directory_view.dart';

class TeamDirectoryState extends State<TeamDirectory> {
  final api = getIt<TeamTools>();
  final selected = <String>{};
  var order = orders.first, filter = filters.first;
  String get key =>
      'team-view:${widget.scope.userId}:${widget.scope.workspaceId}';
  bool get active =>
      mounted &&
      !widget.cubit.isClosed &&
      widget.cubit.currentScope == widget.scope;
  late Future<List<Employee>> future = load();
  Future<List<Employee>> load() async {
    final saved = await api.readView(key);
    if (saved != null &&
        saved.length == 2 &&
        orders.contains(saved.first) &&
        filters.contains(saved.last)) {
      order = saved.first;
      filter = saved.last;
    }
    return directory(
      widget.cubit.repository,
      widget.scope.workspaceId,
      widget.query,
      () => active,
    );
  }

  void change(VoidCallback action) => setState(action);
  Future<void> save() async {
    try {
      if (!active) return;
      if (!await api.saveView(key, [order, filter])) {
        throw StateError('save');
      }
      toast('Team view saved');
    } catch (_) {
      toast('Could not save view');
    }
  }

  void toast(String label) {
    if (active) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(label))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr('Team tools')),
      actions: [
        IconButton(
          onPressed: save,
          tooltip: context.tr('Save team view'),
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder(
        future: future,
        builder: (ctx, s) {
          if (!active) return const SizedBox.shrink();
          if (s.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => change(() => future = load()),
                child: Text(ctx.tr('Retry')),
              ),
            );
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return directoryView(ctx, this, teamView(s.data!, order, filter));
        },
      ),
    ),
  );
}
