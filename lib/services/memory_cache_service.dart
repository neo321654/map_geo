import 'dart:collection';
import 'cache_service.dart';

/// In-memory cache implementation with TTL and LRU eviction
class MemoryCacheService<K, V> implements CacheService<K, V> {
  final int maxSize;
  final Duration defaultTtl;
  
  final LinkedHashMap<K, _CacheEntry<V>> _cache = LinkedHashMap();
  int _hits = 0;
  int _misses = 0;

  MemoryCacheService({
    this.maxSize = 100,
    this.defaultTtl = const Duration(minutes: 5),
  });

  @override
  V? get(K key) {
    final entry = _cache[key];
    
    if (entry == null) {
      _misses++;
      return null;
    }
    
    // Check if entry has expired
    if (entry.isExpired) {
      _cache.remove(key);
      _misses++;
      return null;
    }
    
    // Move to end (most recently used)
    _cache.remove(key);
    _cache[key] = entry;
    
    _hits++;
    return entry.value;
  }

  @override
  void put(K key, V value, {Duration? ttl}) {
    final expiryTime = DateTime.now().add(ttl ?? defaultTtl);
    final entry = _CacheEntry(value, expiryTime);
    
    // Remove existing entry if present
    _cache.remove(key);
    
    // Add new entry
    _cache[key] = entry;
    
    // Evict oldest entries if cache is full
    _evictIfNecessary();
  }

  @override
  void remove(K key) {
    _cache.remove(key);
  }

  @override
  void clear() {
    _cache.clear();
    _hits = 0;
    _misses = 0;
  }

  @override
  CacheStats get stats => CacheStats(
    hits: _hits,
    misses: _misses,
    size: _cache.length,
    maxSize: maxSize,
  );

  /// Remove expired entries from cache
  void cleanExpired() {
    final now = DateTime.now();
    _cache.removeWhere((key, entry) => entry.expiryTime.isBefore(now));
  }

  /// Evict oldest entries if cache exceeds max size
  void _evictIfNecessary() {
    while (_cache.length > maxSize) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
  }
}

/// Cache entry with expiration time
class _CacheEntry<V> {
  final V value;
  final DateTime expiryTime;

  _CacheEntry(this.value, this.expiryTime);

  bool get isExpired => DateTime.now().isAfter(expiryTime);
}

/// Specialized cache for search suggestions
class SearchSuggestionCache extends MemoryCacheService<String, List<dynamic>> {
  SearchSuggestionCache({
    int maxSize = 50,
    Duration defaultTtl = const Duration(minutes: 5),
  }) : super(maxSize: maxSize, defaultTtl: defaultTtl);

  /// Get cached suggestions for a query
  List<dynamic>? getSuggestions(String query) {
    return get(_normalizeQuery(query));
  }

  /// Cache suggestions for a query
  void cacheSuggestions(String query, List<dynamic> suggestions, {Duration? ttl}) {
    put(_normalizeQuery(query), suggestions, ttl: ttl);
  }

  /// Normalize query for consistent caching
  String _normalizeQuery(String query) {
    return query.trim().toLowerCase();
  }

  /// Check if query has cached results
  bool hasCachedResults(String query) {
    return getSuggestions(query) != null;
  }

  /// Get cache key for reverse geocoding
  static String reverseGeocodeKey(double lat, double lon) {
    // Round to 4 decimal places for caching nearby coordinates
    final roundedLat = (lat * 10000).round() / 10000;
    final roundedLon = (lon * 10000).round() / 10000;
    return 'reverse_${roundedLat}_$roundedLon';
  }
}