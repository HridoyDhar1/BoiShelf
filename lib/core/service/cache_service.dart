import 'dart:async';

/// Simple in-memory cache with TTL (Time To Live)
class CacheService {
  static final CacheService _instance = CacheService._internal();

  factory CacheService() {
    return _instance;
  }

  CacheService._internal();

  final Map<String, CacheEntry> _cache = {};
  final Map<String, Timer> _timers = {};

  /// Put item in cache with automatic expiration
  void put<T>(
    String key,
    T value, {
    Duration ttl = const Duration(minutes: 5),
  }) {
    // Cancel existing timer
    _timers[key]?.cancel();

    // Store item
    _cache[key] = CacheEntry(value, DateTime.now().add(ttl));

    // Set expiration timer
    _timers[key] = Timer(ttl, () {
      _cache.remove(key);
      _timers.remove(key);
    });
  }

  /// Get item from cache
  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry == null) return null;

    // Check if expired
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _cache.remove(key);
      _timers[key]?.cancel();
      _timers.remove(key);
      return null;
    }

    return entry.value as T?;
  }

  /// Get item or compute if not in cache
  Future<T> getOrCompute<T>(
    String key,
    Future<T> Function() compute, {
    Duration ttl = const Duration(minutes: 5),
  }) async {
    final cached = get<T>(key);
    if (cached != null) return cached;

    final value = await compute();
    put(key, value, ttl: ttl);
    return value;
  }

  /// Remove item from cache
  void remove(String key) {
    _cache.remove(key);
    _timers[key]?.cancel();
    _timers.remove(key);
  }

  /// Clear all cache
  void clear() {
    _cache.clear();
    for (var timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }

  /// Remove items by prefix
  void removeByPrefix(String prefix) {
    final keysToRemove = _cache.keys
        .where((key) => key.startsWith(prefix))
        .toList();

    for (var key in keysToRemove) {
      remove(key);
    }
  }
}

class CacheEntry {
  final dynamic value;
  final DateTime expiresAt;

  CacheEntry(this.value, this.expiresAt);
}
