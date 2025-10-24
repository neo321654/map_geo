import 'dart:async';
import 'dart:collection';
import '../models/search_suggestion.dart';
import 'geocoding_service.dart';

/// Service for optimizing search performance
class SearchOptimizationService {
  final GeocodingService _geocodingService;
  final SearchCache _cache;
  final RequestManager _requestManager;
  final SearchAnalytics _analytics;
  
  SearchOptimizationService(
    this._geocodingService, {
    SearchCache? cache,
    RequestManager? requestManager,
    SearchAnalytics? analytics,
  }) : _cache = cache ?? SearchCache(),
       _requestManager = requestManager ?? RequestManager(),
       _analytics = analytics ?? SearchAnalytics();
  
  /// Optimized search with caching, request management, and analytics
  Future<List<SearchSuggestion>> searchWithOptimization(String query) async {
    final startTime = DateTime.now();
    
    try {
      // Normalize query
      final normalizedQuery = _normalizeQuery(query);
      
      // Check cache first
      final cachedResults = _cache.get(normalizedQuery);
      if (cachedResults != null) {
        _analytics.recordCacheHit(query);
        return cachedResults;
      }
      
      // Cancel previous requests for this query
      _requestManager.cancelRequest(normalizedQuery);
      
      // Create new request
      final request = _requestManager.createRequest(
        normalizedQuery,
        () => _geocodingService.searchAddress(query),
      );
      
      final results = await request.execute();
      
      // Cache results
      _cache.put(normalizedQuery, results);
      
      // Record analytics
      final duration = DateTime.now().difference(startTime);
      _analytics.recordSearch(query, results.length, duration);
      
      return results;
    } catch (e) {
      _analytics.recordError(query, e);
      rethrow;
    }
  }
  
  /// Get search suggestions with ranking
  Future<List<SearchSuggestion>> getSearchSuggestions(
    String query, {
    int maxResults = 5,
  }) async {
    final results = await searchWithOptimization(query);
    
    // Rank results by relevance
    final rankedResults = _rankResults(query, results);
    
    // Return top results
    return rankedResults.take(maxResults).toList();
  }
  
  /// Preload popular searches
  Future<void> preloadPopularSearches() async {
    final popularQueries = _analytics.getPopularQueries(limit: 20);
    
    for (final query in popularQueries) {
      if (!_cache.contains(query)) {
        try {
          await searchWithOptimization(query);
        } catch (e) {
          // Ignore errors during preloading
        }
      }
    }
  }
  
  /// Clear cache and reset optimization data
  void clearOptimizationData() {
    _cache.clear();
    _requestManager.cancelAllRequests();
    _analytics.reset();
  }
  
  /// Get optimization statistics
  OptimizationStats getStats() {
    return OptimizationStats(
      cacheStats: _cache.getStats(),
      requestStats: _requestManager.getStats(),
      analyticsStats: _analytics.getStats(),
    );
  }
  
  String _normalizeQuery(String query) {
    return query.trim().toLowerCase();
  }
  
  List<SearchSuggestion> _rankResults(String query, List<SearchSuggestion> results) {
    final rankedResults = results.map((suggestion) {
      final score = _calculateRelevanceScore(query, suggestion);
      return RankedSuggestion(suggestion, score);
    }).toList();
    
    // Sort by score (highest first)
    rankedResults.sort((a, b) => b.score.compareTo(a.score));
    
    return rankedResults.map((ranked) => ranked.suggestion).toList();
  }
  
  double _calculateRelevanceScore(String query, SearchSuggestion suggestion) {
    double score = 0.0;
    final queryLower = query.toLowerCase();
    final displayLower = suggestion.displayName.toLowerCase();
    
    // Exact match bonus
    if (displayLower == queryLower) {
      score += 100.0;
    }
    
    // Starts with query bonus
    if (displayLower.startsWith(queryLower)) {
      score += 50.0;
    }
    
    // Contains query bonus
    if (displayLower.contains(queryLower)) {
      score += 25.0;
    }
    
    // Importance score from geocoding service
    if (suggestion.importance != null) {
      score += suggestion.importance! * 20.0;
    }
    
    // Recency bonus (newer suggestions get higher score)
    final age = DateTime.now().difference(suggestion.timestamp);
    if (age.inDays < 1) {
      score += 10.0;
    } else if (age.inDays < 7) {
      score += 5.0;
    }
    
    // Length penalty (shorter names are often more relevant)
    score -= suggestion.displayName.length * 0.1;
    
    return score;
  }
}

/// Cache for search results with LRU eviction
class SearchCache {
  final int maxSize;
  final Duration ttl;
  final LinkedHashMap<String, CacheEntry> _cache = LinkedHashMap();
  
  SearchCache({
    this.maxSize = 100,
    this.ttl = const Duration(minutes: 10),
  });
  
  List<SearchSuggestion>? get(String key) {
    final entry = _cache[key];
    if (entry == null || entry.isExpired) {
      _cache.remove(key);
      return null;
    }
    
    // Move to end (most recently used)
    _cache.remove(key);
    _cache[key] = entry;
    
    return entry.results;
  }
  
  void put(String key, List<SearchSuggestion> results) {
    // Remove existing entry
    _cache.remove(key);
    
    // Add new entry
    _cache[key] = CacheEntry(results, DateTime.now().add(ttl));
    
    // Evict oldest entries if cache is full
    while (_cache.length > maxSize) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
  }
  
  bool contains(String key) {
    final entry = _cache[key];
    return entry != null && !entry.isExpired;
  }
  
  void clear() {
    _cache.clear();
  }
  
  CacheStats getStats() {
    final validEntries = _cache.values.where((entry) => !entry.isExpired).length;
    return CacheStats(
      size: validEntries,
      maxSize: maxSize,
      hitRate: 0.0, // Would need to track hits/misses
    );
  }
}

/// Cache entry with expiration
class CacheEntry {
  final List<SearchSuggestion> results;
  final DateTime expiryTime;
  
  CacheEntry(this.results, this.expiryTime);
  
  bool get isExpired => DateTime.now().isAfter(expiryTime);
}

/// Manager for handling concurrent requests
class RequestManager {
  final Map<String, SearchRequest> _activeRequests = {};
  int _totalRequests = 0;
  int _cancelledRequests = 0;
  
  SearchRequest createRequest(String key, Future<List<SearchSuggestion>> Function() operation) {
    // Cancel existing request for this key
    cancelRequest(key);
    
    final request = SearchRequest(key, operation);
    _activeRequests[key] = request;
    _totalRequests++;
    
    // Clean up when request completes
    request.future.whenComplete(() {
      _activeRequests.remove(key);
    });
    
    return request;
  }
  
  void cancelRequest(String key) {
    final request = _activeRequests[key];
    if (request != null) {
      request.cancel();
      _activeRequests.remove(key);
      _cancelledRequests++;
    }
  }
  
  void cancelAllRequests() {
    final keys = _activeRequests.keys.toList();
    for (final key in keys) {
      cancelRequest(key);
    }
  }
  
  RequestStats getStats() {
    return RequestStats(
      activeRequests: _activeRequests.length,
      totalRequests: _totalRequests,
      cancelledRequests: _cancelledRequests,
    );
  }
}

/// Individual search request with cancellation support
class SearchRequest {
  final String key;
  final Completer<List<SearchSuggestion>> _completer = Completer();
  bool _isCancelled = false;
  
  SearchRequest(this.key, Future<List<SearchSuggestion>> Function() operation) {
    _execute(operation);
  }
  
  Future<List<SearchSuggestion>> get future => _completer.future;
  
  void cancel() {
    if (!_completer.isCompleted) {
      _isCancelled = true;
      _completer.completeError(SearchCancelledException());
    }
  }
  
  Future<void> _execute(Future<List<SearchSuggestion>> Function() operation) async {
    try {
      final results = await operation();
      if (!_isCancelled && !_completer.isCompleted) {
        _completer.complete(results);
      }
    } catch (e) {
      if (!_isCancelled && !_completer.isCompleted) {
        _completer.completeError(e);
      }
    }
  }
  
  Future<List<SearchSuggestion>> execute() => future;
}

/// Analytics for search performance monitoring
class SearchAnalytics {
  final List<SearchEvent> _events = [];
  final Map<String, int> _queryFrequency = {};
  int _cacheHits = 0;
  int _totalSearches = 0;
  
  void recordSearch(String query, int resultCount, Duration duration) {
    _events.add(SearchEvent(
      query: query,
      resultCount: resultCount,
      duration: duration,
      timestamp: DateTime.now(),
      type: SearchEventType.search,
    ));
    
    _queryFrequency[query] = (_queryFrequency[query] ?? 0) + 1;
    _totalSearches++;
    
    // Keep only recent events
    _cleanOldEvents();
  }
  
  void recordCacheHit(String query) {
    _events.add(SearchEvent(
      query: query,
      resultCount: 0,
      duration: Duration.zero,
      timestamp: DateTime.now(),
      type: SearchEventType.cacheHit,
    ));
    
    _cacheHits++;
  }
  
  void recordError(String query, dynamic error) {
    _events.add(SearchEvent(
      query: query,
      resultCount: 0,
      duration: Duration.zero,
      timestamp: DateTime.now(),
      type: SearchEventType.error,
      error: error.toString(),
    ));
  }
  
  List<String> getPopularQueries({int limit = 10}) {
    final sortedQueries = _queryFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedQueries
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }
  
  double getAverageSearchTime() {
    final searchEvents = _events
        .where((event) => event.type == SearchEventType.search)
        .toList();
    
    if (searchEvents.isEmpty) return 0.0;
    
    final totalTime = searchEvents
        .map((event) => event.duration.inMilliseconds)
        .reduce((a, b) => a + b);
    
    return totalTime / searchEvents.length;
  }
  
  double getCacheHitRate() {
    return _totalSearches > 0 ? _cacheHits / _totalSearches : 0.0;
  }
  
  AnalyticsStats getStats() {
    return AnalyticsStats(
      totalSearches: _totalSearches,
      cacheHits: _cacheHits,
      averageSearchTime: getAverageSearchTime(),
      cacheHitRate: getCacheHitRate(),
      popularQueries: getPopularQueries(limit: 5),
    );
  }
  
  void reset() {
    _events.clear();
    _queryFrequency.clear();
    _cacheHits = 0;
    _totalSearches = 0;
  }
  
  void _cleanOldEvents() {
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    _events.removeWhere((event) => event.timestamp.isBefore(cutoff));
  }
}

/// Search event for analytics
class SearchEvent {
  final String query;
  final int resultCount;
  final Duration duration;
  final DateTime timestamp;
  final SearchEventType type;
  final String? error;
  
  const SearchEvent({
    required this.query,
    required this.resultCount,
    required this.duration,
    required this.timestamp,
    required this.type,
    this.error,
  });
}

/// Types of search events
enum SearchEventType {
  search,
  cacheHit,
  error,
}

/// Ranked suggestion with relevance score
class RankedSuggestion {
  final SearchSuggestion suggestion;
  final double score;
  
  const RankedSuggestion(this.suggestion, this.score);
}

/// Cache statistics
class CacheStats {
  final int size;
  final int maxSize;
  final double hitRate;
  
  const CacheStats({
    required this.size,
    required this.maxSize,
    required this.hitRate,
  });
}

/// Request statistics
class RequestStats {
  final int activeRequests;
  final int totalRequests;
  final int cancelledRequests;
  
  const RequestStats({
    required this.activeRequests,
    required this.totalRequests,
    required this.cancelledRequests,
  });
}

/// Analytics statistics
class AnalyticsStats {
  final int totalSearches;
  final int cacheHits;
  final double averageSearchTime;
  final double cacheHitRate;
  final List<String> popularQueries;
  
  const AnalyticsStats({
    required this.totalSearches,
    required this.cacheHits,
    required this.averageSearchTime,
    required this.cacheHitRate,
    required this.popularQueries,
  });
}

/// Combined optimization statistics
class OptimizationStats {
  final CacheStats cacheStats;
  final RequestStats requestStats;
  final AnalyticsStats analyticsStats;
  
  const OptimizationStats({
    required this.cacheStats,
    required this.requestStats,
    required this.analyticsStats,
  });
}

/// Exception thrown when search is cancelled
class SearchCancelledException implements Exception {
  const SearchCancelledException();
  
  @override
  String toString() => 'Search request was cancelled';
}