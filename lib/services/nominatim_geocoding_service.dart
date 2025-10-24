import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/address_search_config.dart';
import 'geocoding_service.dart';

/// OpenStreetMap Nominatim geocoding service implementation
class NominatimGeocodingService implements GeocodingService {
  static const String baseUrl = 'https://nominatim.openstreetmap.org';
  
  final http.Client _httpClient;
  final AddressSearchConfig _config;
  final RateLimiter _rateLimiter;
  final Set<String> _pendingRequests = {};

  NominatimGeocodingService({
    AddressSearchConfig? config,
    http.Client? httpClient,
    RateLimiter? rateLimiter,
  }) : _config = config ?? AddressSearchConfig.defaultConfig,
       _httpClient = httpClient ?? http.Client(),
       _rateLimiter = rateLimiter ?? SimpleRateLimiter(config?.maxRequestsPerMinute ?? 10);

  @override
  AddressSearchConfig get config => _config;

  @override
  Future<List<SearchSuggestion>> searchAddress(String query) async {
    // Validate query length
    if (query.length < _config.minQueryLength) {
      return [];
    }

    // Check rate limiting
    if (!_rateLimiter.isRequestAllowed()) {
      final waitTime = _rateLimiter.getTimeUntilNextRequest();
      throw GeocodingException(
        'Rate limit exceeded. Please wait ${waitTime?.inSeconds ?? 0} seconds.',
        type: GeocodingErrorType.rateLimit,
      );
    }

    // Check for coordinate input
    final coordinates = _parseCoordinates(query);
    if (coordinates != null) {
      final suggestion = await reverseGeocode(coordinates);
      return suggestion != null ? [suggestion] : [];
    }

    final requestId = DateTime.now().millisecondsSinceEpoch.toString();
    _pendingRequests.add(requestId);

    try {
      _rateLimiter.recordRequest();
      
      final uri = Uri.parse('$baseUrl/search').replace(queryParameters: {
        'format': 'json',
        'q': query,
        'addressdetails': '1',
        'limit': _config.maxSuggestions.toString(),
        'accept-language': _config.supportedLanguages.join(','),
      });

      final response = await _httpClient
          .get(uri, headers: {'User-Agent': _config.userAgent})
          .timeout(_config.requestTimeout);

      _pendingRequests.remove(requestId);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((item) => _parseNominatimResponse(item))
            .where((suggestion) => suggestion != null)
            .cast<SearchSuggestion>()
            .toList();
      } else if (response.statusCode == 429) {
        throw GeocodingException(
          'Rate limit exceeded by server',
          code: response.statusCode.toString(),
          type: GeocodingErrorType.rateLimit,
        );
      } else {
        throw GeocodingException(
          'Server error: ${response.statusCode}',
          code: response.statusCode.toString(),
          type: GeocodingErrorType.serverError,
        );
      }
    } on TimeoutException {
      _pendingRequests.remove(requestId);
      throw GeocodingException(
        'Request timeout after ${_config.requestTimeout.inSeconds} seconds',
        type: GeocodingErrorType.timeout,
      );
    } catch (e) {
      _pendingRequests.remove(requestId);
      if (e is GeocodingException) rethrow;
      
      throw GeocodingException(
        'Network error: ${e.toString()}',
        type: GeocodingErrorType.network,
      );
    }
  }

  @override
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates) async {
    if (!_rateLimiter.isRequestAllowed()) {
      final waitTime = _rateLimiter.getTimeUntilNextRequest();
      throw GeocodingException(
        'Rate limit exceeded. Please wait ${waitTime?.inSeconds ?? 0} seconds.',
        type: GeocodingErrorType.rateLimit,
      );
    }

    final requestId = DateTime.now().millisecondsSinceEpoch.toString();
    _pendingRequests.add(requestId);

    try {
      _rateLimiter.recordRequest();
      
      final uri = Uri.parse('$baseUrl/reverse').replace(queryParameters: {
        'format': 'json',
        'lat': coordinates.latitude.toString(),
        'lon': coordinates.longitude.toString(),
        'addressdetails': '1',
        'accept-language': _config.supportedLanguages.join(','),
      });

      final response = await _httpClient
          .get(uri, headers: {'User-Agent': _config.userAgent})
          .timeout(_config.requestTimeout);

      _pendingRequests.remove(requestId);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return _parseNominatimResponse(data);
      } else {
        throw GeocodingException(
          'Reverse geocoding failed: ${response.statusCode}',
          code: response.statusCode.toString(),
          type: GeocodingErrorType.serverError,
        );
      }
    } on TimeoutException {
      _pendingRequests.remove(requestId);
      throw GeocodingException(
        'Request timeout after ${_config.requestTimeout.inSeconds} seconds',
        type: GeocodingErrorType.timeout,
      );
    } catch (e) {
      _pendingRequests.remove(requestId);
      if (e is GeocodingException) rethrow;
      
      throw GeocodingException(
        'Network error: ${e.toString()}',
        type: GeocodingErrorType.network,
      );
    }
  }

  @override
  void cancelPendingRequests() {
    _pendingRequests.clear();
    // Note: http.Client doesn't support request cancellation
    // In a production app, consider using dio package for better cancellation support
  }

  @override
  void dispose() {
    cancelPendingRequests();
    _httpClient.close();
  }

  /// Parse coordinate string (e.g., "55.7558, 37.6173")
  LatLng? _parseCoordinates(String query) {
    final trimmed = query.trim();
    final parts = trimmed.split(',');
    
    if (parts.length == 2) {
      final lat = double.tryParse(parts[0].trim());
      final lon = double.tryParse(parts[1].trim());
      
      if (lat != null && lon != null && 
          SearchSuggestion.isValidCoordinate(lat, lon)) {
        return LatLng(lat, lon);
      }
    }
    
    return null;
  }

  /// Parse Nominatim API response to SearchSuggestion
  SearchSuggestion? _parseNominatimResponse(Map<String, dynamic> data) {
    try {
      return SearchSuggestion.fromJson(data);
    } catch (e) {
      // Log error in production app
      return null;
    }
  }
}

/// Simple rate limiter implementation
class SimpleRateLimiter implements RateLimiter {
  final int maxRequestsPerMinute;
  final List<DateTime> _requestTimes = [];

  SimpleRateLimiter(this.maxRequestsPerMinute);

  @override
  bool isRequestAllowed() {
    _cleanOldRequests();
    return _requestTimes.length < maxRequestsPerMinute;
  }

  @override
  void recordRequest() {
    _cleanOldRequests();
    _requestTimes.add(DateTime.now());
  }

  @override
  Duration? getTimeUntilNextRequest() {
    _cleanOldRequests();
    
    if (_requestTimes.length < maxRequestsPerMinute) {
      return null;
    }
    
    final oldestRequest = _requestTimes.first;
    final nextAllowedTime = oldestRequest.add(const Duration(minutes: 1));
    final now = DateTime.now();
    
    return nextAllowedTime.isAfter(now) 
        ? nextAllowedTime.difference(now) 
        : null;
  }

  @override
  void reset() {
    _requestTimes.clear();
  }

  void _cleanOldRequests() {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 1));
    _requestTimes.removeWhere((time) => time.isBefore(cutoff));
  }
}