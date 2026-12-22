import 'package:hive_ce/hive.dart';

import '../utils/json_utils.dart';

class CachedValue {
  const CachedValue({required this.value, required this.savedAt});

  final Object? value;
  final DateTime savedAt;

  bool isFresh(Duration ttl, {DateTime? now}) {
    final reference = now ?? DateTime.now().toUtc();
    return reference.difference(savedAt) < ttl;
  }

  Map<String, dynamic> get asMap => asJsonMap(value);

  List<dynamic> get asList => value is List ? value as List<dynamic> : const [];
}

abstract class CacheStore {
  Future<CachedValue?> read(String key);

  Future<void> write(String key, Object? value);

  Future<void> delete(String key);

  Future<void> clear();
}

class HiveCacheStore implements CacheStore {
  HiveCacheStore(this._box);

  final Box<dynamic> _box;

  @override
  Future<CachedValue?> read(String key) async {
    final raw = _box.get(key);
    if (raw is! Map) return null;
    final map = asJsonMap(raw);
    final savedAt = asDate(map['savedAt']);
    if (savedAt == null) return null;
    return CachedValue(value: map['value'], savedAt: savedAt);
  }

  @override
  Future<void> write(String key, Object? value) {
    return _box.put(key, <String, dynamic>{
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'value': value,
    });
  }

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() => _box.clear();
}

class InMemoryCacheStore implements CacheStore {
  final Map<String, CachedValue> _entries = <String, CachedValue>{};

  @override
  Future<CachedValue?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, Object? value) async {
    _entries[key] = CachedValue(value: value, savedAt: DateTime.now().toUtc());
  }

  @override
  Future<void> delete(String key) async => _entries.remove(key);

  @override
  Future<void> clear() async => _entries.clear();
}
