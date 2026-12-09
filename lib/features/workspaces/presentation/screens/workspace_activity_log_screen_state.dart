import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_activity_log.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_activity_repository.dart';

import '../widgets/workspace_activity_log_content.dart';
import 'workspace_activity_log_screen.dart';

class WorkspaceActivityLogScreenState
    extends State<WorkspaceActivityLogScreen> {
  String _category = '';
  bool _loading = true;
  String? _error;
  List<WorkspaceActivityLog> _items = const [];
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant WorkspaceActivityLogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.workspaceId != oldWidget.workspaceId) {
      _items = const [];
      _load();
    }
  }

  Future<void> _load() async {
    final revision = ++_revision;
    if (!getIt.isRegistered<WorkspaceActivityRepository>()) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final result = await getIt<WorkspaceActivityRepository>().list(
        widget.workspaceId,
        category: _category,
      );
      if (mounted && _revision == revision) {
        setState(() => (_items = result.items, _loading = false));
      }
    } catch (error) {
      if (mounted && _revision == revision) {
        setState(
          () =>
              (_loading = false, _error = ApiErrorParser.parse(error).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspaceActivityLogContent(
    category: _category,
    loading: _loading,
    error: _error,
    items: _items,
    onRefresh: _load,
    onCategory: (category) {
      if (_category == category) return;
      _category = category;
      _load();
    },
  );
}
