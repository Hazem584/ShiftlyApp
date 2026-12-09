class ShortTtlCache<T> {
  ShortTtlCache({this.ttl = const Duration(seconds: 30)}) {
    _allCaches.add(this);
  }

  static final Set<ShortTtlCache<dynamic>> _allCaches = {};

  static void clearAll() {
    for (final cache in _allCaches) {
      cache.clear();
    }
  }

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
    final future = loader().then((value) {
      if (gen == _generation) {
        _entries[key] = (value: value, at: DateTime.now());
        _inFlight.remove(key);
      }
      return value;
    }).catchError((Object error, StackTrace stack) {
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
