import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

/// Service for analytics and monitoring
class AnalyticsService {
  static AnalyticsService? _instance;
  static AnalyticsService get instance => _instance ??= AnalyticsService._();
  
  AnalyticsService._();
  
  final List<AnalyticsEvent> _events = [];
  final Map<String, dynamic> _metrics = {};
  final List<PerformanceMetric> _performanceMetrics = [];
  final List<ErrorEvent> _errors = [];
  Timer? _flushTimer;
  
  bool _isEnabled = true;
  
  /// Initialize analytics service
  void initialize({bool enabled = true}) {
    _isEnabled = enabled;
    
    if (_isEnabled) {
      // Start periodic flush timer
      _flushTimer = Timer.periodic(
        const Duration(minutes: 5),
        (_) => _flushEvents(),
      );
    }
  }
  
  /// Track search event
  void trackSearch({
    required String query,
    required int resultCount,
    required Duration searchTime,
    String? source,
  }) {
    if (!_isEnabled) return;
    
    _addEvent(AnalyticsEvent(
      name: 'search_performed',
      properties: {
        'query': query,
        'result_count': resultCount,
        'search_time_ms': searchTime.inMilliseconds,
        'source': source ?? 'unknown',
        'query_length': query.length,
      },
      timestamp: DateTime.now(),
    ));
    
    _updateMetric('total_searches', 1);
    _updateMetric('total_search_time_ms', searchTime.inMilliseconds);
  }
  
  /// Track location selection
  void trackLocationSelection({
    required String source,
    required double latitude,
    required double longitude,
    String? address,
    String? selectionMethod,
  }) {
    if (!_isEnabled) return;
    
    _addEvent(AnalyticsEvent(
      name: 'location_selected',
      properties: {
        'source': source,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'selection_method': selectionMethod ?? 'unknown',
      },
      timestamp: DateTime.now(),
    ));
    
    _updateMetric('total_location_selections', 1);
  }
  
  /// Track error event
  void trackError({
    required String errorType,
    required String errorMessage,
    String? context,
    Map<String, dynamic>? additionalData,
  }) {
    if (!_isEnabled) return;
    
    final errorEvent = ErrorEvent(
      type: errorType,
      message: errorMessage,
      context: context,
      additionalData: additionalData,
      timestamp: DateTime.now(),
    );
    
    _errors.add(errorEvent);
    
    _addEvent(AnalyticsEvent(
      name: 'error_occurred',
      properties: {
        'error_type': errorType,
        'error_message': errorMessage,
        'context': context,
        ...?additionalData,
      },
      timestamp: DateTime.now(),
    ));
    
    _updateMetric('total_errors', 1);
    _updateMetric('error_rate', _calculateErrorRate());
  }
  
  /// Track performance metric
  void trackPerformance({
    required String metricName,
    required double value,
    String? unit,
    Map<String, dynamic>? tags,
  }) {
    if (!_isEnabled) return;
    
    final metric = PerformanceMetric(
      name: metricName,
      value: value,
      unit: unit,
      tags: tags,
      timestamp: DateTime.now(),
    );
    
    _performanceMetrics.add(metric);
    
    _addEvent(AnalyticsEvent(
      name: 'performance_metric',
      properties: {
        'metric_name': metricName,
        'value': value,
        'unit': unit,
        ...?tags,
      },
      timestamp: DateTime.now(),
    ));
  }
  
  /// Track user interaction
  void trackUserInteraction({
    required String action,
    required String element,
    String? screen,
    Map<String, dynamic>? properties,
  }) {
    if (!_isEnabled) return;
    
    _addEvent(AnalyticsEvent(
      name: 'user_interaction',
      properties: {
        'action': action,
        'element': element,
        'screen': screen,
        ...?properties,
      },
      timestamp: DateTime.now(),
    ));
  }
  
  /// Track screen view
  void trackScreenView({
    required String screenName,
    String? previousScreen,
    Duration? timeSpent,
  }) {
    if (!_isEnabled) return;
    
    _addEvent(AnalyticsEvent(
      name: 'screen_view',
      properties: {
        'screen_name': screenName,
        'previous_screen': previousScreen,
        'time_spent_ms': timeSpent?.inMilliseconds,
      },
      timestamp: DateTime.now(),
    ));
  }
  
  /// Get analytics summary
  AnalyticsSummary getSummary({Duration? period}) {
    final cutoff = period != null 
        ? DateTime.now().subtract(period)
        : DateTime.now().subtract(const Duration(days: 7));
    
    final recentEvents = _events
        .where((event) => event.timestamp.isAfter(cutoff))
        .toList();
    
    final recentErrors = _errors
        .where((error) => error.timestamp.isAfter(cutoff))
        .toList();
    
    final recentMetrics = _performanceMetrics
        .where((metric) => metric.timestamp.isAfter(cutoff))
        .toList();
    
    return AnalyticsSummary(
      totalEvents: recentEvents.length,
      totalErrors: recentErrors.length,
      errorRate: _calculateErrorRate(events: recentEvents),
      averageSearchTime: _calculateAverageSearchTime(events: recentEvents),
      topSearchQueries: _getTopSearchQueries(events: recentEvents),
      performanceMetrics: _aggregatePerformanceMetrics(recentMetrics),
      period: period ?? const Duration(days: 7),
    );
  }
  
  /// Get error report
  ErrorReport getErrorReport({Duration? period}) {
    final cutoff = period != null 
        ? DateTime.now().subtract(period)
        : DateTime.now().subtract(const Duration(days: 1));
    
    final recentErrors = _errors
        .where((error) => error.timestamp.isAfter(cutoff))
        .toList();
    
    final errorsByType = <String, int>{};
    final errorsByContext = <String, int>{};
    
    for (final error in recentErrors) {
      errorsByType[error.type] = (errorsByType[error.type] ?? 0) + 1;
      if (error.context != null) {
        errorsByContext[error.context!] = (errorsByContext[error.context!] ?? 0) + 1;
      }
    }
    
    return ErrorReport(
      totalErrors: recentErrors.length,
      errorsByType: errorsByType,
      errorsByContext: errorsByContext,
      recentErrors: recentErrors.take(10).toList(),
      period: period ?? const Duration(days: 1),
    );
  }
  
  /// Get performance report
  PerformanceReport getPerformanceReport({Duration? period}) {
    final cutoff = period != null 
        ? DateTime.now().subtract(period)
        : DateTime.now().subtract(const Duration(hours: 1));
    
    final recentMetrics = _performanceMetrics
        .where((metric) => metric.timestamp.isAfter(cutoff))
        .toList();
    
    final metricsByName = <String, List<PerformanceMetric>>{};
    
    for (final metric in recentMetrics) {
      metricsByName.putIfAbsent(metric.name, () => []).add(metric);
    }
    
    final aggregatedMetrics = <String, AggregatedMetric>{};
    
    for (final entry in metricsByName.entries) {
      final values = entry.value.map((m) => m.value).toList();
      aggregatedMetrics[entry.key] = AggregatedMetric(
        name: entry.key,
        count: values.length,
        min: values.reduce(math.min),
        max: values.reduce(math.max),
        average: values.reduce((a, b) => a + b) / values.length,
        median: _calculateMedian(values),
      );
    }
    
    return PerformanceReport(
      totalMetrics: recentMetrics.length,
      aggregatedMetrics: aggregatedMetrics,
      period: period ?? const Duration(hours: 1),
    );
  }
  
  /// Export analytics data
  Map<String, dynamic> exportData({Duration? period}) {
    final summary = getSummary(period: period);
    final errorReport = getErrorReport(period: period);
    final performanceReport = getPerformanceReport(period: period);
    
    return {
      'summary': summary.toJson(),
      'errors': errorReport.toJson(),
      'performance': performanceReport.toJson(),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }
  
  /// Clear analytics data
  void clearData() {
    _events.clear();
    _errors.clear();
    _performanceMetrics.clear();
    _metrics.clear();
  }
  
  /// Dispose analytics service
  void dispose() {
    _flushTimer?.cancel();
    clearData();
  }
  
  void _addEvent(AnalyticsEvent event) {
    _events.add(event);
    
    // Keep only recent events to prevent memory issues
    _cleanOldEvents();
  }
  
  void _updateMetric(String key, dynamic value) {
    if (_metrics.containsKey(key) && value is num) {
      _metrics[key] = (_metrics[key] as num) + value;
    } else {
      _metrics[key] = value;
    }
  }
  
  void _cleanOldEvents() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    _events.removeWhere((event) => event.timestamp.isBefore(cutoff));
    _errors.removeWhere((error) => error.timestamp.isBefore(cutoff));
    _performanceMetrics.removeWhere((metric) => metric.timestamp.isBefore(cutoff));
  }
  
  Future<void> _flushEvents() async {
    // In a real app, send events to analytics backend
    // For now, just clean old events
    _cleanOldEvents();
  }
  
  double _calculateErrorRate({List<AnalyticsEvent>? events}) {
    final eventList = events ?? _events;
    if (eventList.isEmpty) return 0.0;
    
    final errorCount = eventList
        .where((event) => event.name == 'error_occurred')
        .length;
    
    return errorCount / eventList.length;
  }
  
  double _calculateAverageSearchTime({List<AnalyticsEvent>? events}) {
    final eventList = events ?? _events;
    final searchEvents = eventList
        .where((event) => event.name == 'search_performed')
        .toList();
    
    if (searchEvents.isEmpty) return 0.0;
    
    final totalTime = searchEvents
        .map((event) => event.properties['search_time_ms'] as int? ?? 0)
        .reduce((a, b) => a + b);
    
    return totalTime / searchEvents.length;
  }
  
  List<String> _getTopSearchQueries({List<AnalyticsEvent>? events, int limit = 5}) {
    final eventList = events ?? _events;
    final searchEvents = eventList
        .where((event) => event.name == 'search_performed')
        .toList();
    
    final queryFrequency = <String, int>{};
    
    for (final event in searchEvents) {
      final query = event.properties['query'] as String?;
      if (query != null) {
        queryFrequency[query] = (queryFrequency[query] ?? 0) + 1;
      }
    }
    
    final sortedQueries = queryFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedQueries
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }
  
  Map<String, AggregatedMetric> _aggregatePerformanceMetrics(
    List<PerformanceMetric> metrics,
  ) {
    final metricsByName = <String, List<double>>{};
    
    for (final metric in metrics) {
      metricsByName.putIfAbsent(metric.name, () => []).add(metric.value);
    }
    
    final aggregated = <String, AggregatedMetric>{};
    
    for (final entry in metricsByName.entries) {
      final values = entry.value;
      aggregated[entry.key] = AggregatedMetric(
        name: entry.key,
        count: values.length,
        min: values.reduce(math.min),
        max: values.reduce(math.max),
        average: values.reduce((a, b) => a + b) / values.length,
        median: _calculateMedian(values),
      );
    }
    
    return aggregated;
  }
  
  double _calculateMedian(List<double> values) {
    final sorted = List<double>.from(values)..sort();
    final middle = sorted.length ~/ 2;
    
    if (sorted.length % 2 == 0) {
      return (sorted[middle - 1] + sorted[middle]) / 2;
    } else {
      return sorted[middle];
    }
  }
}

/// Analytics event
class AnalyticsEvent {
  final String name;
  final Map<String, dynamic> properties;
  final DateTime timestamp;
  
  const AnalyticsEvent({
    required this.name,
    required this.properties,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'properties': properties,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Error event
class ErrorEvent {
  final String type;
  final String message;
  final String? context;
  final Map<String, dynamic>? additionalData;
  final DateTime timestamp;
  
  const ErrorEvent({
    required this.type,
    required this.message,
    this.context,
    this.additionalData,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'message': message,
      'context': context,
      'additional_data': additionalData,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Performance metric
class PerformanceMetric {
  final String name;
  final double value;
  final String? unit;
  final Map<String, dynamic>? tags;
  final DateTime timestamp;
  
  const PerformanceMetric({
    required this.name,
    required this.value,
    this.unit,
    this.tags,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'value': value,
      'unit': unit,
      'tags': tags,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Aggregated metric
class AggregatedMetric {
  final String name;
  final int count;
  final double min;
  final double max;
  final double average;
  final double median;
  
  const AggregatedMetric({
    required this.name,
    required this.count,
    required this.min,
    required this.max,
    required this.average,
    required this.median,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'count': count,
      'min': min,
      'max': max,
      'average': average,
      'median': median,
    };
  }
}

/// Analytics summary
class AnalyticsSummary {
  final int totalEvents;
  final int totalErrors;
  final double errorRate;
  final double averageSearchTime;
  final List<String> topSearchQueries;
  final Map<String, AggregatedMetric> performanceMetrics;
  final Duration period;
  
  const AnalyticsSummary({
    required this.totalEvents,
    required this.totalErrors,
    required this.errorRate,
    required this.averageSearchTime,
    required this.topSearchQueries,
    required this.performanceMetrics,
    required this.period,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'total_events': totalEvents,
      'total_errors': totalErrors,
      'error_rate': errorRate,
      'average_search_time': averageSearchTime,
      'top_search_queries': topSearchQueries,
      'performance_metrics': performanceMetrics.map(
        (key, value) => MapEntry(key, value.toJson())
      ),
      'period_hours': period.inHours,
    };
  }
}

/// Error report
class ErrorReport {
  final int totalErrors;
  final Map<String, int> errorsByType;
  final Map<String, int> errorsByContext;
  final List<ErrorEvent> recentErrors;
  final Duration period;
  
  const ErrorReport({
    required this.totalErrors,
    required this.errorsByType,
    required this.errorsByContext,
    required this.recentErrors,
    required this.period,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'total_errors': totalErrors,
      'errors_by_type': errorsByType,
      'errors_by_context': errorsByContext,
      'recent_errors': recentErrors.map((e) => e.toJson()).toList(),
      'period_hours': period.inHours,
    };
  }
}

/// Performance report
class PerformanceReport {
  final int totalMetrics;
  final Map<String, AggregatedMetric> aggregatedMetrics;
  final Duration period;
  
  const PerformanceReport({
    required this.totalMetrics,
    required this.aggregatedMetrics,
    required this.period,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'total_metrics': totalMetrics,
      'aggregated_metrics': aggregatedMetrics.map(
        (key, value) => MapEntry(key, value.toJson())
      ),
      'period_hours': period.inHours,
    };
  }
}

/// Analytics helper for common tracking scenarios
class AnalyticsHelper {
  /// Track search with automatic timing
  static Future<T> trackSearchOperation<T>(
    String query,
    Future<T> Function() operation, {
    String? source,
  }) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      final result = await operation();
      
      stopwatch.stop();
      
      // Determine result count based on result type
      int resultCount = 0;
      if (result is List) {
        resultCount = result.length;
      } else if (result != null) {
        resultCount = 1;
      }
      
      AnalyticsService.instance.trackSearch(
        query: query,
        resultCount: resultCount,
        searchTime: stopwatch.elapsed,
        source: source,
      );
      
      return result;
    } catch (e) {
      stopwatch.stop();
      
      AnalyticsService.instance.trackError(
        errorType: 'search_error',
        errorMessage: e.toString(),
        context: 'search_operation',
        additionalData: {
          'query': query,
          'source': source,
          'duration_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      rethrow;
    }
  }
  
  /// Track performance of any operation
  static Future<T> trackPerformance<T>(
    String operationName,
    Future<T> Function() operation, {
    Map<String, dynamic>? tags,
  }) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      final result = await operation();
      
      stopwatch.stop();
      
      AnalyticsService.instance.trackPerformance(
        metricName: '${operationName}_duration',
        value: stopwatch.elapsedMilliseconds.toDouble(),
        unit: 'milliseconds',
        tags: tags,
      );
      
      return result;
    } catch (e) {
      stopwatch.stop();
      
      AnalyticsService.instance.trackError(
        errorType: 'performance_error',
        errorMessage: e.toString(),
        context: operationName,
        additionalData: {
          'duration_ms': stopwatch.elapsedMilliseconds,
          ...?tags,
        },
      );
      
      rethrow;
    }
  }
}