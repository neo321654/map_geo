import 'geocoding_service.dart';

/// Error handler for geocoding operations with localization support
class ErrorHandler {
  /// Get localized error message for an exception
  static String getErrorMessage(Exception error, String locale) {
    if (error is GeocodingException) {
      return _getLocalizedGeocodingError(error, locale);
    }
    
    return _getLocalizedGenericError(locale);
  }
  
  /// Determine if an error should trigger a retry
  static bool shouldRetry(Exception error) {
    if (error is GeocodingException) {
      final retryConfig = RetryConfig();
      return retryConfig.shouldRetry(error.type);
    }
    
    return false;
  }
  
  /// Calculate delay for retry attempt with exponential backoff
  static Duration getRetryDelay(int attemptCount, {RetryConfig? config}) {
    final retryConfig = config ?? const RetryConfig();
    return retryConfig.getDelayForAttempt(attemptCount);
  }
  
  /// Get localized geocoding error messages
  static String _getLocalizedGeocodingError(GeocodingException error, String locale) {
    final messages = _getErrorMessages(locale);
    
    switch (error.type) {
      case GeocodingErrorType.network:
        return messages['network'] ?? 'Check internet connection';
      case GeocodingErrorType.timeout:
        return messages['timeout'] ?? 'Connection timeout';
      case GeocodingErrorType.rateLimit:
        return messages['rateLimit'] ?? 'Please wait before searching again';
      case GeocodingErrorType.serverError:
        return messages['serverError'] ?? 'Service temporarily unavailable';
      case GeocodingErrorType.noResults:
        return messages['noResults'] ?? 'No locations found';
      case GeocodingErrorType.invalidQuery:
        return messages['invalidQuery'] ?? 'Invalid search query';
      case GeocodingErrorType.unknown:
      default:
        return messages['unknown'] ?? 'Search failed. Please try again.';
    }
  }
  
  /// Get generic error message
  static String _getLocalizedGenericError(String locale) {
    final messages = _getErrorMessages(locale);
    return messages['generic'] ?? 'An error occurred. Please try again.';
  }
  
  /// Get error messages for locale
  static Map<String, String> _getErrorMessages(String locale) {
    switch (locale.toLowerCase()) {
      case 'ru':
        return _russianErrorMessages;
      case 'en':
      default:
        return _englishErrorMessages;
    }
  }
  
  /// English error messages
  static const Map<String, String> _englishErrorMessages = {
    'network': 'Check internet connection',
    'timeout': 'Connection timeout',
    'rateLimit': 'Please wait before searching again',
    'serverError': 'Service temporarily unavailable',
    'noResults': 'No locations found',
    'invalidQuery': 'Invalid search query',
    'unknown': 'Search failed. Please try again.',
    'generic': 'An error occurred. Please try again.',
  };
  
  /// Russian error messages
  static const Map<String, String> _russianErrorMessages = {
    'network': 'Проверьте подключение к интернету',
    'timeout': 'Превышено время ожидания',
    'rateLimit': 'Подождите перед следующим поиском',
    'serverError': 'Сервис временно недоступен',
    'noResults': 'Местоположения не найдены',
    'invalidQuery': 'Неверный поисковый запрос',
    'unknown': 'Поиск не удался. Попробуйте еще раз.',
    'generic': 'Произошла ошибка. Попробуйте еще раз.',
  };
}

/// Retry mechanism with exponential backoff
class RetryManager {
  final RetryConfig config;
  int _attemptCount = 0;
  
  RetryManager({RetryConfig? config}) 
      : config = config ?? const RetryConfig();
  
  /// Execute operation with retry logic
  Future<T> execute<T>(Future<T> Function() operation) async {
    _attemptCount = 0;
    
    while (_attemptCount < config.maxAttempts) {
      try {
        _attemptCount++;
        return await operation();
      } catch (e) {
        final isLastAttempt = _attemptCount >= config.maxAttempts;
        final shouldRetry = ErrorHandler.shouldRetry(e as Exception);
        
        if (isLastAttempt || !shouldRetry) {
          rethrow;
        }
        
        // Wait before retry
        final delay = config.getDelayForAttempt(_attemptCount);
        await Future.delayed(delay);
      }
    }
    
    throw StateError('Retry logic error - should not reach here');
  }
  
  /// Reset attempt counter
  void reset() {
    _attemptCount = 0;
  }
  
  /// Get current attempt count
  int get attemptCount => _attemptCount;
  
  /// Check if more attempts are available
  bool get hasMoreAttempts => _attemptCount < config.maxAttempts;
}

/// Circuit breaker pattern for preventing cascading failures
class CircuitBreaker {
  final int failureThreshold;
  final Duration timeout;
  final Duration resetTimeout;
  
  int _failureCount = 0;
  DateTime? _lastFailureTime;
  CircuitBreakerState _state = CircuitBreakerState.closed;
  
  CircuitBreaker({
    this.failureThreshold = 5,
    this.timeout = const Duration(seconds: 30),
    this.resetTimeout = const Duration(minutes: 1),
  });
  
  /// Execute operation through circuit breaker
  Future<T> execute<T>(Future<T> Function() operation) async {
    if (_state == CircuitBreakerState.open) {
      if (_shouldAttemptReset()) {
        _state = CircuitBreakerState.halfOpen;
      } else {
        throw GeocodingException(
          'Circuit breaker is open',
          type: GeocodingErrorType.serverError,
        );
      }
    }
    
    try {
      final result = await operation();
      _onSuccess();
      return result;
    } catch (e) {
      _onFailure();
      rethrow;
    }
  }
  
  void _onSuccess() {
    _failureCount = 0;
    _state = CircuitBreakerState.closed;
  }
  
  void _onFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();
    
    if (_failureCount >= failureThreshold) {
      _state = CircuitBreakerState.open;
    }
  }
  
  bool _shouldAttemptReset() {
    if (_lastFailureTime == null) return true;
    
    return DateTime.now().difference(_lastFailureTime!) > resetTimeout;
  }
  
  /// Get current circuit breaker state
  CircuitBreakerState get state => _state;
  
  /// Reset circuit breaker
  void reset() {
    _failureCount = 0;
    _lastFailureTime = null;
    _state = CircuitBreakerState.closed;
  }
}

/// Circuit breaker states
enum CircuitBreakerState {
  closed,   // Normal operation
  open,     // Failing fast
  halfOpen, // Testing if service recovered
}