import 'search_suggestion.dart';

/// Enum representing the current status of a search operation
enum SearchStatus { 
  idle, 
  loading, 
  success, 
  error 
}

/// Immutable state class for location search functionality
class LocationSearchState {
  final SearchStatus status;
  final List<SearchSuggestion> suggestions;
  final String? errorMessage;
  final String? currentQuery;

  const LocationSearchState({
    this.status = SearchStatus.idle,
    this.suggestions = const [],
    this.errorMessage,
    this.currentQuery,
  });

  /// Factory constructor for idle state
  factory LocationSearchState.idle() {
    return const LocationSearchState(
      status: SearchStatus.idle,
      suggestions: [],
      errorMessage: null,
      currentQuery: null,
    );
  }

  /// Factory constructor for loading state
  factory LocationSearchState.loading(String query) {
    return LocationSearchState(
      status: SearchStatus.loading,
      suggestions: const [],
      errorMessage: null,
      currentQuery: query,
    );
  }

  /// Factory constructor for success state
  factory LocationSearchState.success(
    List<SearchSuggestion> suggestions, 
    String query
  ) {
    return LocationSearchState(
      status: SearchStatus.success,
      suggestions: suggestions,
      errorMessage: null,
      currentQuery: query,
    );
  }

  /// Factory constructor for error state
  factory LocationSearchState.error(String errorMessage, String? query) {
    return LocationSearchState(
      status: SearchStatus.error,
      suggestions: const [],
      errorMessage: errorMessage,
      currentQuery: query,
    );
  }

  /// Validates state transitions
  bool canTransitionTo(SearchStatus newStatus) {
    switch (status) {
      case SearchStatus.idle:
        return true; // Can transition to any state from idle
      case SearchStatus.loading:
        return newStatus == SearchStatus.success || 
               newStatus == SearchStatus.error ||
               newStatus == SearchStatus.idle;
      case SearchStatus.success:
        return newStatus == SearchStatus.loading || 
               newStatus == SearchStatus.idle;
      case SearchStatus.error:
        return newStatus == SearchStatus.loading || 
               newStatus == SearchStatus.idle;
    }
  }

  /// Creates a copy with updated fields
  LocationSearchState copyWith({
    SearchStatus? status,
    List<SearchSuggestion>? suggestions,
    String? errorMessage,
    String? currentQuery,
  }) {
    final newStatus = status ?? this.status;
    
    // Validate state transition
    if (!canTransitionTo(newStatus)) {
      throw StateError(
        'Invalid state transition from ${this.status} to $newStatus'
      );
    }

    return LocationSearchState(
      status: newStatus,
      suggestions: suggestions ?? this.suggestions,
      errorMessage: errorMessage ?? this.errorMessage,
      currentQuery: currentQuery ?? this.currentQuery,
    );
  }

  /// Convenience getters for common state checks
  bool get isIdle => status == SearchStatus.idle;
  bool get isLoading => status == SearchStatus.loading;
  bool get isSuccess => status == SearchStatus.success;
  bool get isError => status == SearchStatus.error;
  bool get hasResults => suggestions.isNotEmpty;
  bool get hasError => errorMessage != null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationSearchState &&
        other.status == status &&
        other.suggestions.length == suggestions.length &&
        other.errorMessage == errorMessage &&
        other.currentQuery == currentQuery;
  }

  @override
  int get hashCode {
    return Object.hash(
      status,
      suggestions.length,
      errorMessage,
      currentQuery,
    );
  }

  @override
  String toString() {
    return 'LocationSearchState('
        'status: $status, '
        'suggestions: ${suggestions.length}, '
        'error: $errorMessage, '
        'query: $currentQuery'
        ')';
  }
}