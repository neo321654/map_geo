import '../models/address_search_config.dart';
import 'package:flutter/material.dart';

/// Service for managing application configuration
class ConfigurationService {
  static ConfigurationService? _instance;
  static ConfigurationService get instance => _instance ??= ConfigurationService._();
  
  ConfigurationService._();
  
  // Configuration storage (in a real app, use SharedPreferences or similar)
  final Map<String, dynamic> _config = {};
  bool _isInitialized = false;
  
  /// Initialize configuration service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Load default configuration
    await _loadDefaultConfig();
    
    // Load user preferences (simulate async operation)
    await Future.delayed(const Duration(milliseconds: 200));
    
    _isInitialized = true;
  }
  
  /// Get address search configuration
  AddressSearchConfig getAddressSearchConfig() {
    final searchConfig = _config['addressSearch'] as Map<String, dynamic>?;
    return AddressSearchConfig.fromSettings(searchConfig);
  }
  
  /// Update address search configuration
  Future<void> updateAddressSearchConfig(AddressSearchConfig config) async {
    _config['addressSearch'] = config.toSettings();
    await _saveConfig();
  }
  
  /// Get map configuration
  MapConfig getMapConfig() {
    final mapConfig = _config['map'] as Map<String, dynamic>?;
    return MapConfig.fromSettings(mapConfig ?? {});
  }
  
  /// Update map configuration
  Future<void> updateMapConfig(MapConfig config) async {
    _config['map'] = config.toSettings();
    await _saveConfig();
  }
  
  /// Get UI configuration
  UIConfig getUIConfig() {
    final uiConfig = _config['ui'] as Map<String, dynamic>?;
    return UIConfig.fromSettings(uiConfig ?? {});
  }
  
  /// Update UI configuration
  Future<void> updateUIConfig(UIConfig config) async {
    _config['ui'] = config.toSettings();
    await _saveConfig();
  }
  
  /// Get debug configuration
  DebugConfig getDebugConfig() {
    final debugConfig = _config['debug'] as Map<String, dynamic>?;
    return DebugConfig.fromSettings(debugConfig ?? {});
  }
  
  /// Update debug configuration
  Future<void> updateDebugConfig(DebugConfig config) async {
    _config['debug'] = config.toSettings();
    await _saveConfig();
  }
  
  /// Get configuration value by key
  T? getValue<T>(String key, {T? defaultValue}) {
    return _config[key] as T? ?? defaultValue;
  }
  
  /// Set configuration value by key
  Future<void> setValue<T>(String key, T value) async {
    _config[key] = value;
    await _saveConfig();
  }
  
  /// Reset configuration to defaults
  Future<void> resetToDefaults() async {
    _config.clear();
    await _loadDefaultConfig();
    await _saveConfig();
  }
  
  /// Export configuration as JSON
  Map<String, dynamic> exportConfig() {
    return Map<String, dynamic>.from(_config);
  }
  
  /// Import configuration from JSON
  Future<void> importConfig(Map<String, dynamic> config) async {
    _config.clear();
    _config.addAll(config);
    await _saveConfig();
  }
  
  /// Check if configuration is valid
  bool validateConfig() {
    try {
      // Validate each configuration section
      getAddressSearchConfig().validate();
      getMapConfig().validate();
      getUIConfig().validate();
      getDebugConfig().validate();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get configuration version
  String getConfigVersion() {
    return _config['version'] as String? ?? '1.0.0';
  }
  
  /// Update configuration version
  Future<void> updateConfigVersion(String version) async {
    _config['version'] = version;
    await _saveConfig();
  }
  
  Future<void> _loadDefaultConfig() async {
    _config.addAll({
      'version': '1.0.0',
      'addressSearch': AddressSearchConfig.defaultConfig.toSettings(),
      'map': MapConfig.defaultConfig.toSettings(),
      'ui': UIConfig.defaultConfig.toSettings(),
      'debug': DebugConfig.defaultConfig.toSettings(),
    });
  }
  
  Future<void> _saveConfig() async {
    // Simulate async save operation
    // In a real app, save to SharedPreferences, file, or backend
    await Future.delayed(const Duration(milliseconds: 100));
  }
}

/// Map configuration
class MapConfig {
  final String defaultTileUrl;
  final List<String> tileSubdomains;
  final double defaultZoom;
  final double minZoom;
  final double maxZoom;
  final bool enableRotation;
  final bool enablePinchZoom;
  final String userAgent;
  final Duration animationDuration;
  
  const MapConfig({
    this.defaultTileUrl = 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
    this.tileSubdomains = const ['a', 'b', 'c', 'd'],
    this.defaultZoom = 12.0,
    this.minZoom = 1.0,
    this.maxZoom = 18.0,
    this.enableRotation = true,
    this.enablePinchZoom = true,
    this.userAgent = 'FlutterMapAutocomplete/1.0',
    this.animationDuration = const Duration(milliseconds: 500),
  });
  
  static const MapConfig defaultConfig = MapConfig();
  
  /// Create from settings map
  factory MapConfig.fromSettings(Map<String, dynamic> settings) {
    return MapConfig(
      defaultTileUrl: settings['defaultTileUrl'] as String? ?? 
          'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
      tileSubdomains: (settings['tileSubdomains'] as List<dynamic>?)
          ?.cast<String>() ?? const ['a', 'b', 'c', 'd'],
      defaultZoom: settings['defaultZoom'] as double? ?? 12.0,
      minZoom: settings['minZoom'] as double? ?? 1.0,
      maxZoom: settings['maxZoom'] as double? ?? 18.0,
      enableRotation: settings['enableRotation'] as bool? ?? true,
      enablePinchZoom: settings['enablePinchZoom'] as bool? ?? true,
      userAgent: settings['userAgent'] as String? ?? 'FlutterMapAutocomplete/1.0',
      animationDuration: Duration(
        milliseconds: settings['animationDurationMs'] as int? ?? 500
      ),
    );
  }
  
  /// Convert to settings map
  Map<String, dynamic> toSettings() {
    return {
      'defaultTileUrl': defaultTileUrl,
      'tileSubdomains': tileSubdomains,
      'defaultZoom': defaultZoom,
      'minZoom': minZoom,
      'maxZoom': maxZoom,
      'enableRotation': enableRotation,
      'enablePinchZoom': enablePinchZoom,
      'userAgent': userAgent,
      'animationDurationMs': animationDuration.inMilliseconds,
    };
  }
  
  /// Validate configuration
  void validate() {
    if (defaultZoom < minZoom || defaultZoom > maxZoom) {
      throw ConfigurationException('Default zoom must be between min and max zoom');
    }
    if (minZoom < 0 || maxZoom > 20) {
      throw ConfigurationException('Zoom levels must be between 0 and 20');
    }
    if (tileSubdomains.isEmpty) {
      throw ConfigurationException('Tile subdomains cannot be empty');
    }
    if (userAgent.trim().isEmpty) {
      throw ConfigurationException('User agent cannot be empty');
    }
  }
  
  /// Create a copy with updated fields
  MapConfig copyWith({
    String? defaultTileUrl,
    List<String>? tileSubdomains,
    double? defaultZoom,
    double? minZoom,
    double? maxZoom,
    bool? enableRotation,
    bool? enablePinchZoom,
    String? userAgent,
    Duration? animationDuration,
  }) {
    return MapConfig(
      defaultTileUrl: defaultTileUrl ?? this.defaultTileUrl,
      tileSubdomains: tileSubdomains ?? this.tileSubdomains,
      defaultZoom: defaultZoom ?? this.defaultZoom,
      minZoom: minZoom ?? this.minZoom,
      maxZoom: maxZoom ?? this.maxZoom,
      enableRotation: enableRotation ?? this.enableRotation,
      enablePinchZoom: enablePinchZoom ?? this.enablePinchZoom,
      userAgent: userAgent ?? this.userAgent,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }
}

/// UI configuration
class UIConfig {
  final String theme;
  final String locale;
  final bool enableAnimations;
  final bool enableHapticFeedback;
  final double textScaleFactor;
  final bool enableAccessibility;
  final Duration toastDuration;
  final bool showDebugInfo;
  
  const UIConfig({
    this.theme = 'system',
    this.locale = 'en',
    this.enableAnimations = true,
    this.enableHapticFeedback = true,
    this.textScaleFactor = 1.0,
    this.enableAccessibility = true,
    this.toastDuration = const Duration(seconds: 3),
    this.showDebugInfo = false,
  });
  
  static const UIConfig defaultConfig = UIConfig();
  
  /// Create from settings map
  factory UIConfig.fromSettings(Map<String, dynamic> settings) {
    return UIConfig(
      theme: settings['theme'] as String? ?? 'system',
      locale: settings['locale'] as String? ?? 'en',
      enableAnimations: settings['enableAnimations'] as bool? ?? true,
      enableHapticFeedback: settings['enableHapticFeedback'] as bool? ?? true,
      textScaleFactor: settings['textScaleFactor'] as double? ?? 1.0,
      enableAccessibility: settings['enableAccessibility'] as bool? ?? true,
      toastDuration: Duration(
        seconds: settings['toastDurationSeconds'] as int? ?? 3
      ),
      showDebugInfo: settings['showDebugInfo'] as bool? ?? false,
    );
  }
  
  /// Convert to settings map
  Map<String, dynamic> toSettings() {
    return {
      'theme': theme,
      'locale': locale,
      'enableAnimations': enableAnimations,
      'enableHapticFeedback': enableHapticFeedback,
      'textScaleFactor': textScaleFactor,
      'enableAccessibility': enableAccessibility,
      'toastDurationSeconds': toastDuration.inSeconds,
      'showDebugInfo': showDebugInfo,
    };
  }
  
  /// Validate configuration
  void validate() {
    if (!['light', 'dark', 'system'].contains(theme)) {
      throw ConfigurationException('Invalid theme: $theme');
    }
    if (textScaleFactor < 0.5 || textScaleFactor > 3.0) {
      throw ConfigurationException('Text scale factor must be between 0.5 and 3.0');
    }
    if (toastDuration.inSeconds < 1 || toastDuration.inSeconds > 10) {
      throw ConfigurationException('Toast duration must be between 1 and 10 seconds');
    }
  }
  
  /// Create a copy with updated fields
  UIConfig copyWith({
    String? theme,
    String? locale,
    bool? enableAnimations,
    bool? enableHapticFeedback,
    double? textScaleFactor,
    bool? enableAccessibility,
    Duration? toastDuration,
    bool? showDebugInfo,
  }) {
    return UIConfig(
      theme: theme ?? this.theme,
      locale: locale ?? this.locale,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      enableAccessibility: enableAccessibility ?? this.enableAccessibility,
      toastDuration: toastDuration ?? this.toastDuration,
      showDebugInfo: showDebugInfo ?? this.showDebugInfo,
    );
  }
}

/// Debug configuration
class DebugConfig {
  final bool enableLogging;
  final String logLevel;
  final bool enablePerformanceMonitoring;
  final bool enableNetworkLogging;
  final bool enableCrashReporting;
  final bool showPerformanceOverlay;
  final bool enableInspector;
  final int maxLogEntries;
  
  const DebugConfig({
    this.enableLogging = false,
    this.logLevel = 'info',
    this.enablePerformanceMonitoring = false,
    this.enableNetworkLogging = false,
    this.enableCrashReporting = true,
    this.showPerformanceOverlay = false,
    this.enableInspector = false,
    this.maxLogEntries = 1000,
  });
  
  static const DebugConfig defaultConfig = DebugConfig();
  
  /// Create from settings map
  factory DebugConfig.fromSettings(Map<String, dynamic> settings) {
    return DebugConfig(
      enableLogging: settings['enableLogging'] as bool? ?? false,
      logLevel: settings['logLevel'] as String? ?? 'info',
      enablePerformanceMonitoring: settings['enablePerformanceMonitoring'] as bool? ?? false,
      enableNetworkLogging: settings['enableNetworkLogging'] as bool? ?? false,
      enableCrashReporting: settings['enableCrashReporting'] as bool? ?? true,
      showPerformanceOverlay: settings['showPerformanceOverlay'] as bool? ?? false,
      enableInspector: settings['enableInspector'] as bool? ?? false,
      maxLogEntries: settings['maxLogEntries'] as int? ?? 1000,
    );
  }
  
  /// Convert to settings map
  Map<String, dynamic> toSettings() {
    return {
      'enableLogging': enableLogging,
      'logLevel': logLevel,
      'enablePerformanceMonitoring': enablePerformanceMonitoring,
      'enableNetworkLogging': enableNetworkLogging,
      'enableCrashReporting': enableCrashReporting,
      'showPerformanceOverlay': showPerformanceOverlay,
      'enableInspector': enableInspector,
      'maxLogEntries': maxLogEntries,
    };
  }
  
  /// Validate configuration
  void validate() {
    if (!['debug', 'info', 'warning', 'error'].contains(logLevel)) {
      throw ConfigurationException('Invalid log level: $logLevel');
    }
    if (maxLogEntries < 100 || maxLogEntries > 10000) {
      throw ConfigurationException('Max log entries must be between 100 and 10000');
    }
  }
  
  /// Create a copy with updated fields
  DebugConfig copyWith({
    bool? enableLogging,
    String? logLevel,
    bool? enablePerformanceMonitoring,
    bool? enableNetworkLogging,
    bool? enableCrashReporting,
    bool? showPerformanceOverlay,
    bool? enableInspector,
    int? maxLogEntries,
  }) {
    return DebugConfig(
      enableLogging: enableLogging ?? this.enableLogging,
      logLevel: logLevel ?? this.logLevel,
      enablePerformanceMonitoring: enablePerformanceMonitoring ?? this.enablePerformanceMonitoring,
      enableNetworkLogging: enableNetworkLogging ?? this.enableNetworkLogging,
      enableCrashReporting: enableCrashReporting ?? this.enableCrashReporting,
      showPerformanceOverlay: showPerformanceOverlay ?? this.showPerformanceOverlay,
      enableInspector: enableInspector ?? this.enableInspector,
      maxLogEntries: maxLogEntries ?? this.maxLogEntries,
    );
  }
}

/// Configuration exception
class ConfigurationException implements Exception {
  final String message;
  
  const ConfigurationException(this.message);
  
  @override
  String toString() => 'ConfigurationException: $message';
}

/// Configuration manager for runtime updates
class ConfigurationManager {
  static ConfigurationManager? _instance;
  static ConfigurationManager get instance => _instance ??= ConfigurationManager._();
  
  ConfigurationManager._();
  
  final List<VoidCallback> _listeners = [];
  
  /// Add configuration change listener
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }
  
  /// Remove configuration change listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }
  
  /// Notify listeners of configuration changes
  void notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }
  
  /// Update configuration and notify listeners
  Future<void> updateConfiguration(String key, dynamic value) async {
    await ConfigurationService.instance.setValue(key, value);
    notifyListeners();
  }
  
  /// Reset configuration and notify listeners
  Future<void> resetConfiguration() async {
    await ConfigurationService.instance.resetToDefaults();
    notifyListeners();
  }
}

/// Configuration builder widget for reactive configuration updates
class ConfigurationBuilder extends StatefulWidget {
  final Widget Function(BuildContext context) builder;
  
  const ConfigurationBuilder({
    super.key,
    required this.builder,
  });
  
  @override
  State<ConfigurationBuilder> createState() => _ConfigurationBuilderState();
}

class _ConfigurationBuilderState extends State<ConfigurationBuilder> {
  @override
  void initState() {
    super.initState();
    ConfigurationManager.instance.addListener(_onConfigurationChanged);
  }
  
  @override
  void dispose() {
    ConfigurationManager.instance.removeListener(_onConfigurationChanged);
    super.dispose();
  }
  
  void _onConfigurationChanged() {
    if (mounted) {
      setState(() {});
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return widget.builder(context);
  }
}

/// Typedef for void callback
typedef VoidCallback = void Function();