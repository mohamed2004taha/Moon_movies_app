/// Small in-memory cache with per-entry expiry. Concurrent requests for the
/// same key share one pending future, and failed lookups are not kept.
class TtlCache<T> {
  TtlCache(this.ttl, {this.maxEntries = 2000, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Duration ttl;
  final int maxEntries;
  final DateTime Function() _now;
  final _entries = <String, ({DateTime expires, Future<T> value})>{};

  Future<T> get(String key, Future<T> Function() load) {
    final entry = _entries[key];
    if (entry != null && _now().isBefore(entry.expires)) return entry.value;

    if (_entries.length >= maxEntries) {
      _entries.removeWhere((_, value) => !_now().isBefore(value.expires));
      if (_entries.length >= maxEntries) _entries.remove(_entries.keys.first);
    }
    final value = load();
    _entries[key] = (expires: _now().add(ttl), value: value);
    value.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_entries[key]?.value, value)) _entries.remove(key);
      },
    );
    return value;
  }

  void clear() => _entries.clear();
}
