import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/address_search_config.dart';
import 'cache_service.dart';
import 'geocoding_service.dart';
import 'memory_cache_service.dart';

/// Geocoding service wrapper that adds caching functionality
class CachedGeocodingService implements GeocodingService {
  final GeocodingService _baseService;
  final SearchSuggestionCache _cache;
  final bool _enableCaching;

  CachedGeocodingService(
    this._baseService, {
    SearchSuggestionCache? cache,
    bool? enableCaching,
  }) : _cache = cache ?? SearchSuggestionCache(
         maxSize: 50,
         defaultTtl: _baseService.config.cacheTimeout,
       ),
       _enableCaching = enableCaching ?? _baseService.config.enableCaching;

  @override
  AddressSearchConfig get config => _baseService.config;

  @override
  Future<List<SearchSuggestion>> searchAddress(String query) async {
    if (!_enableCaching) {
      return _baseService.searchAddress(query);
    }

    // Check cache first
    final cachedResults = _cache.getSuggestions(query);
    if (cachedResults != null) {
      try {
        return cachedResults
            .map((json) => SearchSuggestion.fromJson(json))
            .toList();
      } catch (e) {
        // If cached data is corrupted, remove it and continue
        _cache.remove(_normalizeQuery(query));
      }
    }

    // Fetch from base service
    final results = await _baseService.searchAddress(query);
    
    // Cache the results
    if (results.isNotEmpty) {
      final jsonResults = results.map((suggestion) => suggestion.toJson()).toList();
      _cache.cacheSuggestions(query, jsonResults);
    }

    return results;
  }

  @override
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates) async {
    if (!_enableCaching) {
      return _baseService.reverseGeocode(coordinates);
    }

    final cacheKey = SearchSuggestionCache.reverseGeocodeKey(
      coordinates.latitude, 
      coordinates.longitude
    );

    // Check cache first
    final cachedResults = _cache.get(cacheKey);
    if (cachedResults != null && cachedResults.isNotEmpty) {
      try {
        return SearchSuggestion.fromJson(cachedResults.first);
      } catch (e) {
        // If cached data is corrupted, remove it and continue
        _cache.remove(cacheKey);
      }
    }

    // Fetch from base service
    final result = await _baseService.reverseGeocode(coordinates);
    
    // Cache the result
    if (result != null) {
      _cache.put(cacheKey, [result.toJson()]);
    }

    return result;
  }

  @override
  void cancelPendingRequests() {
    _baseService.cancelPendingRequests();
  }

  @override
  void dispose() {
    _baseService.dispose();
    _cache.clear();
  }

  /// Clear all cached data
  void clearCache() {
    _cache.clear();
  }

  /// Get cache statistics
  CacheStats get cacheStats => _cache.stats;

  /// Clean expired entries from cache
  void cleanExpiredCache() {
    _cache.cleanExpired();
  }

  /// Check if query has cached results
  bool hasCachedResults(String query) {
    return _cache.hasCachedResults(query);
  }

  String _normalizeQuery(String query) {
    return query.trim().toLowerCase();
  }
}