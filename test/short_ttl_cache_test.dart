import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';

void main() {
  test('an older result cannot replace data loaded after clear', () async {
    final cache = ShortTtlCache<String>();
    final old = Completer<String>();
    final beforeClear = cache.getOrFetch('tasks', () => old.future);
    cache.clear();
    await cache.getOrFetch('tasks', () async => 'current');

    old.complete('obsolete');
    expect(await beforeClear, 'obsolete');
    expect(await cache.getOrFetch('tasks', () async => 'missing'), 'current');
  });

  test(
    'an older failure cannot remove a request started after clear',
    () async {
      final cache = ShortTtlCache<String>();
      final old = Completer<String>();
      final obsolete = cache.getOrFetch('tasks', () => old.future);
      final failed = expectLater(obsolete, throwsStateError);
      cache.clear();
      final current = Completer<String>();
      final refreshed = cache.getOrFetch('tasks', () => current.future);

      old.completeError(StateError('old request failed'));
      await failed;
      expect(
        cache.getOrFetch('tasks', () async => 'duplicate'),
        same(refreshed),
      );
      current.complete('current');
      expect(await refreshed, 'current');
    },
  );
}
