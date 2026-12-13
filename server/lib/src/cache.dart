// In-memory cache. Requests for the same key share one future, and
// failures aren't cached.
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

    if (_entries.length >= maxEntries) _evict();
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

  void _evict() {
    _entries.removeWhere((_, entry) => !_now().isBefore(entry.expires));
    if (_entries.length >= maxEntries) _entries.remove(_entries.keys.first);
  }
}
