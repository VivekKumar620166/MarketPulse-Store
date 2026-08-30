class SwrEntry<T> {
  final T value;
  final DateTime cachedAt;

  const SwrEntry({required this.value, required this.cachedAt});

  bool isExpired(Duration ttl, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return current.difference(cachedAt) >= ttl;
  }
}

abstract class KeyValueCache {
  Future<void> write(String key, String rawJson);
  Future<String?> read(String key);
  Future<void> remove(String key);
  Future<void> clear();
}

class InMemoryKeyValueCache implements KeyValueCache {
  final Map<String, String> _store = {};

  @override
  Future<void> write(String key, String rawJson) async {
    _store[key] = rawJson;
  }

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
