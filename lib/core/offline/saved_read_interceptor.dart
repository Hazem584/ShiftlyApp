import 'dart:async';

import 'package:dio/dio.dart';

import 'read_sync_cubit.dart';
import 'saved_read_context.dart';
import 'saved_read_policy.dart';
import 'saved_read_request.dart';
import 'saved_read_store.dart';

class SavedReadInterceptor extends Interceptor {
  SavedReadInterceptor(
    this.sync, {
    required this.hasSession,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ReadSyncCubit sync;
  final bool Function() hasSession;
  final DateTime Function() _now;
  static const _context = 'savedReadContext';
  static final _mutationPath = RegExp(
    r'/(attendance|shifts|shift-templates|leave-requests|operations)(/|$)',
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra.containsKey(_context)) return handler.next(options);
    final owner = sync.owner, workspace = sync.workspaceId;
    final category = workspace == null
        ? null
        : SavedReadPolicy.category(options, workspace);
    if (owner != null && category != null && hasSession()) {
      final key = sync.store.key(owner, savedReadRequestUrl(options));
      options.extra[_context] = SavedReadContext(
        owner,
        sync.generation,
        category,
        key,
      );
      sync.begin(category);
      if (sync.store.read(key, owner, _now().toUtc()) != null) {
        options.connectTimeout = const Duration(seconds: 5);
        options.receiveTimeout = const Duration(seconds: 5);
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final context = response.requestOptions.extra[_context];
    if (context is SavedReadContext && _current(context)) {
      final now = _now().toUtc();
      unawaited(
        sync.store.write(
          context.key,
          SavedRead(owner: context.owner, data: response.data, updatedAt: now),
        ),
      );
      sync.finish(context.category, updatedAt: now);
    } else if (response.requestOptions.method != 'GET' &&
        _mutationPath.hasMatch(response.requestOptions.path) &&
        sync.owner != null &&
        (response.statusCode ?? 500) < 300) {
      unawaited(sync.store.clearOwner(sync.owner!));
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final context = err.requestOptions.extra[_context];
    if (context is SavedReadContext && _current(context)) {
      if (SavedReadPolicy.connectionFailure(err)) {
        final saved = sync.store.read(
          context.key,
          context.owner,
          _now().toUtc(),
        );
        if (saved != null) {
          sync.finish(
            context.category,
            updatedAt: saved.updatedAt,
            saved: true,
          );
          handler.resolve(
            Response(
              requestOptions: err.requestOptions,
              data: saved.data,
              statusCode: 200,
              extra: {'fromSavedRead': true, 'updatedAt': saved.updatedAt},
            ),
          );
          return;
        }
      } else if (const {401, 403, 404}.contains(err.response?.statusCode)) {
        unawaited(sync.store.remove(context.key));
      }
      if (_current(context)) sync.finish(context.category, failed: true);
    }
    handler.next(err);
  }

  bool _current(SavedReadContext context) =>
      hasSession() && sync.current(context.owner, context.generation);
}
