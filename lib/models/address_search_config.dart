/// Configuration class for address search functionality
class AddressSearchConfig {
  final int minQueryLength;
  final Duration debounceDelay;
  final int maxSuggestions;
  final Duration cacheTimeout;
  final List<String> supportedLanguages;
  final Duration requestTimeout;
  final int maxRequestsPerMinute;
  final bool enableCaching;
  final String userAgent;

  const AddressSearchConfig({
    this.minQueryLength = 3,
    this.debounceDelay = const Duration(milliseconds: 300),
    this.maxSuggestions = 5,
    this.cacheTimeout = const Duration(minutes: 5),
    this.supportedLanguages = const ['en', 'ru'],
    this.requestTimeout = const Duration(seconds: 10),
    this.maxRequestsPerMinute = 10,
    this.enableCaching = true,
    this.userAgent = 'FlutterMapAutocomplete/1.0',
  });

  /// Default configuration instance
  static const AddressSearchConfig defaultConfig = AddressSearchConfig();

  /// Validates configuration parameters
  void validate() {
    if (minQueryLength < 1) {
      throw ArgumentError('minQueryLength must be at least 1');
    }
    if (debounceDelay.inMilliseconds < 0) {
      throw ArgumentError('debounceDelay cannot be negative');
    }
    if (maxSuggestions < 1) {
      throw ArgumentError('maxSuggestions must be at least 1');
    }
    if (cacheTimeout.inSeconds < 0) {
      throw ArgumentError('cacheTimeout cannot be negative');
    }
    if (requestTimeout.inSeconds < 1) {
      throw ArgumentError('requestTimeout must be at least 1 second');
    }
    if (maxRequestsPerMinute < 1) {
      throw ArgumentError('maxRequestsPerMinute must be at least 1');
    }
    if (supportedLanguages.isEmpty) {
      throw ArgumentError('supportedLanguages cannot be empty');
    }
    if (userAgent.trim().isEmpty) {
      throw ArgumentError('userAgent cannot be empty');
    }
  }

  /// Creates configuration from app settings or environment
  factory AddressSearchConfig.fromSettings(Map<String, dynamic>? settings) {
    if (settings == null) return AddressSearchConfig.defaultConfig;

    final config = AddressSearchConfig(
      minQueryLength: settings['minQueryLength'] as int? ?? 3,
      debounceDelay: Duration(
        milliseconds: settings['debounceDelayMs'] as int? ?? 300
      ),
      maxSuggestions: settings['maxSuggestions'] as int? ?? 5,
      cacheTimeout: Duration(
        minutes: settings['cacheTimeoutMinutes'] as int? ?? 5
      ),
      supportedLanguages: (settings['supportedLanguages'] as List<dynamic>?)
          ?.cast<String>() ?? const ['en', 'ru'],
      requestTimeout: Duration(
        seconds: settings['requestTimeoutSeconds'] as int? ?? 10
      ),
      maxRequestsPerMinute: settings['maxRequestsPerMinute'] as int? ?? 10,
      enableCaching: settings['enableCaching'] as bool? ?? true,
      userAgent: settings['userAgent'] as String? ?? 'FlutterMapAutocomplete/1.0',
    );

    config.validate();
    return config;
  }

  /// Converts configuration to settings map
  Map<String, dynamic> toSettings() {
    return {
      'minQueryLength': minQueryLength,
      'debounceDelayMs': debounceDelay.inMilliseconds,
      'maxSuggestions': maxSuggestions,
      'cacheTimeoutMinutes': cacheTimeout.inMinutes,
      'supportedLanguages': supportedLanguages,
      'requestTimeoutSeconds': requestTimeout.inSeconds,
      'maxRequestsPerMinute': maxRequestsPerMinute,
      'enableCaching': enableCaching,
      'userAgent': userAgent,
    };
  }

  /// Creates a copy with updated fields
  AddressSearchConfig copyWith({
    int? minQueryLength,
    Duration? debounceDelay,
    int? maxSuggestions,
    Duration? cacheTimeout,
    List<String>? supportedLanguages,
    Duration? requestTimeout,
    int? maxRequestsPerMinute,
    bool? enableCaching,
    String? userAgent,
  }) {
    final config = AddressSearchConfig(
      minQueryLength: minQueryLength ?? this.minQueryLength,
      debounceDelay: debounceDelay ?? this.debounceDelay,
      maxSuggestions: maxSuggestions ?? this.maxSuggestions,
      cacheTimeout: cacheTimeout ?? this.cacheTimeout,
      supportedLanguages: supportedLanguages ?? this.supportedLanguages,
      requestTimeout: requestTimeout ?? this.requestTimeout,
      maxRequestsPerMinute: maxRequestsPerMinute ?? this.maxRequestsPerMinute,
      enableCaching: enableCaching ?? this.enableCaching,
      userAgent: userAgent ?? this.userAgent,
    );

    config.validate();
    return config;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddressSearchConfig &&
        other.minQueryLength == minQueryLength &&
        other.debounceDelay == debounceDelay &&
        other.maxSuggestions == maxSuggestions &&
        other.cacheTimeout == cacheTimeout &&
        other.supportedLanguages.length == supportedLanguages.length &&
        other.requestTimeout == requestTimeout &&
        other.maxRequestsPerMinute == maxRequestsPerMinute &&
        other.enableCaching == enableCaching &&
        other.userAgent == userAgent;
  }

  @override
  int get hashCode {
    return Object.hash(
      minQueryLength,
      debounceDelay,
      maxSuggestions,
      cacheTimeout,
      supportedLanguages.length,
      requestTimeout,
      maxRequestsPerMinute,
      enableCaching,
      userAgent,
    );
  }

  @override
  String toString() {
    return 'AddressSearchConfig('
        'minQueryLength: $minQueryLength, '
        'debounceDelay: ${debounceDelay.inMilliseconds}ms, '
        'maxSuggestions: $maxSuggestions, '
        'cacheTimeout: ${cacheTimeout.inMinutes}min'
        ')';
  }
}