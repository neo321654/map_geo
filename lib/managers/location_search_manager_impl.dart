import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/location_search_state.dart';
import '../models/address_search_config.dart';
import '../services/cache_service.dart';
import '../services/geocoding_service.dart';
import '../services/cached_geocoding_service.dart';
import '../services/nominatim_geocoding_service.dart';
import '../services/memory_cache_service.dart';
import '../services/error_handler.dart';
import 'location_search_manager.dart';

/// Concrete implementation of LocationSearchManager
class LocationSearchManagerImpl extends LocationSearchManager {
  final GeocodingService _geocodingService;
  final AddressSearchConfig _config;
  
  LocationSearchState _state = LocationSearchState.idle();
  Timer? _debounceTimer;
  String? _lastQuery;

  LocationSearchManagerImpl(
    this._geocodingService, {
    AddressSearchConfig? config,
  }) : _config = config ?? AddressSearchConfig.defaultConfig;

  @override
  LocationSearchState get state => _state;

  @override
  List<SearchSuggestion> get suggestions => _state.suggestions;

  @override
  bool get isLoading => _state.isLoading;

  @override
  String? get errorMessage => _state.errorMessage;

  @override
  Future<void> searchAddress(String query) async {
    final trimmedQuery = query.trim();
    
    // Cancel previous debounce timer
    _debounceTimer?.cancel();
    
    // Clear suggestions if query is too short
    if (trimmedQuery.length < _config.minQueryLength) {
      _updateState(LocationSearchState.idle());
      return;
    }
    
    // Skip if same query
    if (trimmedQuery == _lastQuery && _state.isSuccess) {
      return;
    }
    
    // Set up debounced search
    _debounceTimer = Timer(_config.debounceDelay, () {
      _performSearch(trimmedQuery);
    });
  }

  Future<void> _performSearch(String query) async {
    _lastQuery = query;
    _updateState(LocationSearchState.loading(query));
    
    try {
      final suggestions = await _geocodingService.searchAddress(query);
      
      // Check if this is still the current query
      if (_lastQuery == query) {
        if (suggestions.isEmpty) {
          _updateState(LocationSearchState.error('No results found', query));
        } else {
          _updateState(LocationSearchState.success(suggestions, query));
        }
      }
    } catch (e) {
      // Check if this is still the current query
      if (_lastQuery == query) {
        final errorMessage = _getErrorMessage(e);
        _updateState(LocationSearchState.error(errorMessage, query));
      }
    }
  }

  @override
  void selectSuggestion(SearchSuggestion suggestion) {
    // Update state to show selected suggestion
    _updateState(LocationSearchState.success([suggestion], _lastQuery ?? ''));
    
    // Clear debounce timer
    _debounceTimer?.cancel();
  }

  @override
  void clearSuggestions() {
    _debounceTimer?.cancel();
    _lastQuery = null;
    _updateState(LocationSearchState.idle());
  }

  @override
  void cancelPendingRequests() {
    _debounceTimer?.cancel();
    _geocodingService.cancelPendingRequests();
    
    if (_state.isLoading) {
      _updateState(LocationSearchState.idle());
    }
  }

  void _updateState(LocationSearchState newState) {
    if (_state != newState) {
      _state = newState;
      notifyListeners();
    }
  }

  String _getErrorMessage(dynamic error) {
    // Use error handler with locale support
    // For now, default to English. In a real app, get locale from context
    return ErrorHandler.getErrorMessage(error as Exception, 'en');
  }

  @override
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates) async {
    try {
      return await _geocodingService.reverseGeocode(coordinates);
    } catch (e) {
      // Log error in production app
      return null;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _geocodingService.dispose();
    super.dispose();
  }
}

/// Enhanced LocationSearchManager with caching integration
class CachedLocationSearchManager extends LocationSearchManagerImpl {
  final CachedGeocodingService _cachedService;
  
  CachedLocationSearchManager(
    this._cachedService, {
    AddressSearchConfig? config,
  }) : super(_cachedService, config: config);
  
  /// Check if query has cached results
  bool hasCachedResults(String query) {
    return _cachedService.hasCachedResults(query);
  }
  
  /// Clear all cached data
  void clearCache() {
    _cachedService.clearCache();
  }
  
  /// Get cache statistics
  CacheStats get cacheStats => _cachedService.cacheStats;
  
  /// Clean expired cache entries
  void cleanExpiredCache() {
    _cachedService.cleanExpiredCache();
  }
  
  /// Invalidate cache for specific query
  void invalidateQuery(String query) {
    // Clear cache and reset state if current query matches
    if (state.currentQuery == query) {
      clearSuggestions();
    }
  }
  
  @override
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates) async {
    return _cachedService.reverseGeocode(coordinates);
  }
}

/// Factory class for creating LocationSearchManager instances
class LocationSearchManagerFactory {
  /// Create a LocationSearchManager with default configuration
  static LocationSearchManager create({
    GeocodingService? geocodingService,
    AddressSearchConfig? config,
    bool enableCaching = true,
  }) {
    final actualConfig = config ?? AddressSearchConfig.defaultConfig;
    final baseService = geocodingService ?? _createDefaultGeocodingService(actualConfig);
    
    if (enableCaching && actualConfig.enableCaching) {
      final cachedService = CachedGeocodingService(baseService);
      return CachedLocationSearchManager(cachedService, config: actualConfig);
    } else {
      return LocationSearchManagerImpl(baseService, config: actualConfig);
    }
  }
  
  /// Create LocationSearchManager with custom cache configuration
  static CachedLocationSearchManager createWithCache({
    GeocodingService? geocodingService,
    AddressSearchConfig? config,
    SearchSuggestionCache? cache,
  }) {
    final actualConfig = config ?? AddressSearchConfig.defaultConfig;
    final baseService = geocodingService ?? _createDefaultGeocodingService(actualConfig);
    final cachedService = CachedGeocodingService(baseService, cache: cache);
    
    return CachedLocationSearchManager(cachedService, config: actualConfig);
  }
  
  static GeocodingService _createDefaultGeocodingService(AddressSearchConfig config) {
    return NominatimGeocodingService(config: config);
  }
}