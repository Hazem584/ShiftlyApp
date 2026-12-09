class ShortTtlCache<T> {
  ShortTtlCache({this.ttl = const Duration(seconds: 30)});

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

    final generation = _generation;
    final future = loader()
        .then((value) {
          if (generation == _generation) {
            _entries[key] = (value: value, at: DateTime.now());
          }
          return value;
        })
        .whenComplete(() {
          if (generation == _generation) _inFlight.remove(key);
        });
    if (generation == _generation) _inFlight[key] = future;
    return future;
  }

  void clear() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }
}
