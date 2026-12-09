class ShortTtlCache<T> {
  ShortTtlCache({this.ttl = const Duration(seconds: 30)});

  final Duration ttl;
  final Map<String, ({T value, DateTime at})> _entries = {};
  final Map<String, Future<T>> _inFlight = {};

  Future<T> getOrFetch(String key, Future<T> Function() loader) {
    final cached = _entries[key];
    if (cached != null && DateTime.now().difference(cached.at) < ttl) {
      return Future.value(cached.value);
    }
    final active = _inFlight[key];
    if (active != null) return active;

    final future = loader().then((value) {
      _entries[key] = (value: value, at: DateTime.now());
      _inFlight.remove(key);
      return value;
    }).catchError((Object error, StackTrace stack) {
      _inFlight.remove(key);
      Error.throwWithStackTrace(error, stack);
    });
    _inFlight[key] = future;
    return future;
  }

  void clear() {
    _entries.clear();
    _inFlight.clear();
  }
}
