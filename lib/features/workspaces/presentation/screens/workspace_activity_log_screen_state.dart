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
  bool _loading = true, _loadingMore = false, _hasNext = false;
  int _page = 1, _revision = 0;
  String? _error;
  List<WorkspaceActivityLog> _items = const [];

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

  Future<void> _load({bool more = false}) async {
    final nextPage = more ? _page + 1 : 1;
    final revision = ++_revision;
    if (!getIt.isRegistered<WorkspaceActivityRepository>()) {
      setState(() => (_loading = false, _loadingMore = false));
      return;
    }
    setState(
      () => more ? _loadingMore = true : (_loading = true, _error = null),
    );
    try {
      final res = await getIt<WorkspaceActivityRepository>().list(
        widget.workspaceId,
        category: _category,
        page: nextPage,
      );
      if (!mounted || _revision != revision) return;
      setState(() {
        _page = nextPage;
        _hasNext = res.hasNext;
        _items = more ? [..._items, ...res.items] : res.items;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (mounted && _revision == revision) {
        setState(
          () => (
            _loading = false,
            _loadingMore = false,
            _error = ApiErrorParser.parse(error).message,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspaceActivityLogContent(
    category: _category,
    loading: _loading,
    loadingMore: _loadingMore,
    hasNext: _hasNext,
    error: _error,
    items: _items,
    onRefresh: () => _load(),
    onLoadMore: () => _load(more: true),
    onCategory: (c) {
      if (_category != c) {
        _category = c;
        _load();
      }
    },
  );
}
