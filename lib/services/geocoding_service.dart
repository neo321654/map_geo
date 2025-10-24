import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/address_search_config.dart';

/// Abstract interface for geocoding services
abstract class GeocodingService {
  /// Configuration for the geocoding service
  AddressSearchConfig get config;
  
  /// Search for locations based on address query
  Future<List<SearchSuggestion>> searchAddress(String query);
  
  /// Convert coordinates to address (reverse geocoding)
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates);
  
  /// Cancel any pending requests
  void cancelPendingRequests();
  
  /// Dispose of resources
  void dispose();
}

/// Exception thrown when geocoding service encounters an error
class GeocodingException implements Exception {
  final String message;
  final String? code;
  final GeocodingErrorType type;
  
  const GeocodingException(
    this.message, {
    this.code,
    this.type = GeocodingErrorType.unknown,
  });
  
  @override
  String toString() => 'GeocodingException: $message (${type.name})';
}

/// Types of geocoding errors for better error handling
enum GeocodingErrorType {
  network,
  timeout,
  rateLimit,
  invalidQuery,
  noResults,
  serverError,
  unknown,
}

/// Rate limiting interface for geocoding services
abstract class RateLimiter {
  /// Check if request is allowed
  bool isRequestAllowed();
  
  /// Record a request
  void recordRequest();
  
  /// Get time until next request is allowed
  Duration? getTimeUntilNextRequest();
  
  /// Reset rate limiting counters
  void reset();
}

/// Retry configuration for failed requests
class RetryConfig {
  final int maxAttempts;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;
  final List<GeocodingErrorType> retryableErrors;
  
  const RetryConfig({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 500),
    this.backoffMultiplier = 2.0,
    this.maxDelay = const Duration(seconds: 10),
    this.retryableErrors = const [
      GeocodingErrorType.network,
      GeocodingErrorType.timeout,
      GeocodingErrorType.serverError,
    ],
  });
  
  /// Calculate delay for given attempt number
  Duration getDelayForAttempt(int attempt) {
    if (attempt <= 0) return Duration.zero;
    
    final delay = initialDelay * 
        (backoffMultiplier * (attempt - 1));
    
    return delay > maxDelay ? maxDelay : delay;
  }
  
  /// Check if error type should be retried
  bool shouldRetry(GeocodingErrorType errorType) {
    return retryableErrors.contains(errorType);
  }
}