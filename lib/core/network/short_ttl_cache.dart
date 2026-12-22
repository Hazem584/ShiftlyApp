class ShortTtlCache<T> {
  ShortTtlCache({this.resource, this.ttl = const Duration(seconds: 30)}) {
    _allCaches.removeWhere((ref) => ref.target == null);
    _allCaches.add(WeakReference(this));
  }

  static final Set<WeakReference<ShortTtlCache<dynamic>>> _allCaches = {};

  static int _epoch = 0;
  static int get sessionEpoch => _epoch;

  static void clearAll() {
    _epoch++;
    for (final cache in _allCaches) {
      cache.target?.clear();
    }
  }

  static void invalidateWrite(String path) {
    for (final reference in _allCaches) {
      final cache = reference.target;
      final resource = cache?.resource;
      if (resource != null && path.split('/').contains(resource)) {
        cache?.clear();
      }
    }
  }

  final String? resource;
  final Duration ttl;
  final Map<String, ({T value, DateTime at})> _entries = {};
  final Map<String, Future<T>> _inFlight = {};
  int _generation = 0;

  Future<T> getOrFetch(String key, Future<T> Function() loader) {
    final cached = _entries[key];
    if (cached != null && DateTime.now().difference(cached.at) < ttl) {
      return Future.value(cached.value);
    }
    final active = _inFlight[key];
    if (active != null) return active;

    final gen = _generation;
    final future = loader()
        .then((value) {
          if (gen == _generation) {
            final now = DateTime.now();
            _entries.removeWhere((_, item) => now.difference(item.at) >= ttl);
            if (_entries.length >= 32) _entries.remove(_entries.keys.first);
            _entries[key] = (value: value, at: now);
            _inFlight.remove(key);
          }
          return value;
        })
        .catchError((Object error, StackTrace stack) {
          if (gen == _generation) _inFlight.remove(key);
          Error.throwWithStackTrace(error, stack);
        });
    _inFlight[key] = future;
    return future;
  }

  void clear() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }
}
