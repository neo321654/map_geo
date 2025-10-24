/// Generic cache service interface
abstract class CacheService<K, V> {
  /// Get value from cache
  V? get(K key);
  
  /// Put value in cache with optional TTL
  void put(K key, V value, {Duration? ttl});
  
  /// Remove value from cache
  void remove(K key);
  
  /// Clear all cache entries
  void clear();
  
  /// Get cache statistics
  CacheStats get stats;
}

/// Cache statistics for monitoring
class CacheStats {
  final int hits;
  final int misses;
  final int size;
  final int maxSize;
  
  const CacheStats({
    required this.hits,
    required this.misses,
    required this.size,
    required this.maxSize,
  });
  
  double get hitRate => hits + misses > 0 ? hits / (hits + misses) : 0.0;
}