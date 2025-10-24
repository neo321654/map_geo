# Design Document

## Overview

The Address Search Enhancement builds upon the existing Flutter map application to provide a unified, reusable address search component that can be integrated across multiple screens. The design leverages the current flutter_map implementation and extends it with a robust geocoding service layer, improved state management, and a shared widget architecture.

The system will transform the existing single-screen location picker into a modular, reusable component that maintains consistent behavior and appearance across the People, Events, and Registration sections of the app.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    UI[User Interface Layer] --> SM[State Management Layer]
    SM --> SL[Service Layer]
    SL --> API[External APIs]
    
    subgraph UI
        ASW[AddressSearchWidget]
        MP[MapPickerWidget]
        SL1[SuggestionsList]
    end
    
    subgraph SM
        LSM[LocationSearchManager]
        CS[CacheService]
    end
    
    subgraph SL
        GS[GeocodingService]
        DS[DebounceService]
        LS[LocalizationService]
    end
    
    subgraph API
        OSM[OpenStreetMap Nominatim]
        ALT[Alternative Geocoder]
    end
```

### Component Interaction Flow

```mermaid
sequenceDiagram
    participant User
    participant AddressSearchWidget
    participant LocationSearchManager
    participant GeocodingService
    participant MapController
    
    User->>AddressSearchWidget: Types address
    AddressSearchWidget->>LocationSearchManager: Search query (debounced)
    LocationSearchManager->>GeocodingService: Request geocoding
    GeocodingService->>LocationSearchManager: Return suggestions
    LocationSearchManager->>AddressSearchWidget: Update suggestions
    AddressSearchWidget->>User: Display suggestions
    User->>AddressSearchWidget: Select suggestion
    AddressSearchWidget->>MapController: Move to location
    MapController->>User: Update map view
```

## Components and Interfaces

### 1. AddressSearchWidget (Reusable UI Component)

**Purpose**: Unified search input component used across all location picker screens

**Key Features**:
- Text input field with search icon
- Autocomplete dropdown with suggestions
- Loading state indicator
- Error state handling
- Localization support

**Interface**:
```dart
class AddressSearchWidget extends StatefulWidget {
  final Function(LatLng) onLocationSelected;
  final String? initialAddress;
  final String? placeholder;
  final bool enabled;
  final TextStyle? textStyle;
  
  const AddressSearchWidget({
    required this.onLocationSelected,
    this.initialAddress,
    this.placeholder,
    this.enabled = true,
    this.textStyle,
  });
}
```

### 2. LocationSearchManager (State Management)

**Purpose**: Centralized state management for address search functionality

**Responsibilities**:
- Coordinate between UI and services
- Manage search state (loading, results, errors)
- Handle caching of recent searches
- Implement debouncing logic

**Interface**:
```dart
class LocationSearchManager extends ChangeNotifier {
  List<SearchSuggestion> get suggestions;
  bool get isLoading;
  String? get errorMessage;
  
  Future<void> searchAddress(String query);
  void selectSuggestion(SearchSuggestion suggestion);
  void clearSuggestions();
}
```

### 3. GeocodingService (External API Integration)

**Purpose**: Handle communication with geocoding APIs

**Features**:
- Primary: OpenStreetMap Nominatim API
- Fallback: Alternative free geocoding service
- Request rate limiting
- Response parsing and validation
- Error handling and retry logic

**Interface**:
```dart
abstract class GeocodingService {
  Future<List<SearchSuggestion>> searchAddress(String query);
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates);
}

class NominatimGeocodingService implements GeocodingService {
  static const String baseUrl = 'https://nominatim.openstreetmap.org';
  static const int maxResults = 5;
  static const Duration timeout = Duration(seconds: 10);
}
```

### 4. Enhanced MapPickerWidget

**Purpose**: Wrapper component that combines map and search functionality

**Features**:
- Integrates AddressSearchWidget with FlutterMap
- Handles both tap-to-select and search-to-select
- Manages marker placement and map positioning
- Provides callback for location selection

### 5. CacheService (Performance Optimization)

**Purpose**: Cache recent search results to reduce API calls

**Features**:
- In-memory cache with TTL (5 minutes)
- LRU eviction policy
- Serializable cache entries for persistence

## Data Models

### SearchSuggestion Model

```dart
class SearchSuggestion {
  final String displayName;
  final String address;
  final LatLng coordinates;
  final String? city;
  final String? country;
  final double? importance;
  final DateTime timestamp;
  
  const SearchSuggestion({
    required this.displayName,
    required this.address,
    required this.coordinates,
    this.city,
    this.country,
    this.importance,
    required this.timestamp,
  });
}
```

### LocationSearchState Model

```dart
enum SearchStatus { idle, loading, success, error }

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
}
```

### Configuration Model

```dart
class AddressSearchConfig {
  final int minQueryLength;
  final Duration debounceDelay;
  final int maxSuggestions;
  final Duration cacheTimeout;
  final List<String> supportedLanguages;
  
  const AddressSearchConfig({
    this.minQueryLength = 3,
    this.debounceDelay = Duration(milliseconds: 300),
    this.maxSuggestions = 5,
    this.cacheTimeout = Duration(minutes: 5),
    this.supportedLanguages = const ['en', 'ru'],
  });
}
```

## Error Handling

### Error Categories and Responses

1. **Network Errors**
   - Connection timeout: Show "Connection timeout" message
   - No internet: Show "Check internet connection" message
   - Server error: Show "Service temporarily unavailable" message

2. **Search Errors**
   - No results found: Show "No locations found" message
   - Invalid coordinates: Show "Invalid coordinate format" message
   - Query too short: No error, just clear suggestions

3. **Rate Limiting**
   - Too many requests: Show "Please wait before searching again" message
   - Implement exponential backoff for retries

### Error Recovery Strategies

```dart
class ErrorHandler {
  static String getErrorMessage(Exception error, String locale) {
    // Return localized error messages
  }
  
  static bool shouldRetry(Exception error) {
    // Determine if request should be retried
  }
  
  static Duration getRetryDelay(int attemptCount) {
    // Calculate exponential backoff delay
  }
}
```

## Testing Strategy

### Unit Testing

**LocationSearchManager Tests**:
- Search query processing and debouncing
- State transitions (idle → loading → success/error)
- Cache hit/miss scenarios
- Error handling for various failure modes

**GeocodingService Tests**:
- API request formatting and parsing
- Rate limiting enforcement
- Timeout handling
- Response validation

**AddressSearchWidget Tests**:
- User input handling and validation
- Suggestion selection behavior
- Loading and error state display
- Accessibility features

### Integration Testing

**End-to-End Search Flow**:
- Complete search from input to map positioning
- Cross-screen consistency verification
- Performance under various network conditions
- Localization accuracy

**Map Integration Tests**:
- Coordinate accuracy between search and map
- Marker placement verification
- Zoom level appropriateness
- Tap vs search interaction consistency

### Performance Testing

**Load Testing**:
- Rapid typing simulation
- Concurrent search requests
- Memory usage during extended use
- Cache effectiveness measurement

**Network Testing**:
- Slow connection simulation
- Intermittent connectivity handling
- API rate limit compliance
- Fallback service activation

## Implementation Phases

### Phase 1: Core Infrastructure
- Implement GeocodingService with Nominatim API
- Create LocationSearchManager with basic state management
- Set up debouncing and rate limiting
- Implement basic caching mechanism

### Phase 2: UI Components
- Develop AddressSearchWidget with search input
- Create suggestion dropdown component
- Implement loading and error states
- Add localization support

### Phase 3: Map Integration
- Enhance existing MapPickerWidget
- Integrate search with map positioning
- Implement marker management
- Add zoom level optimization

### Phase 4: Multi-Screen Integration
- Refactor existing location picker screens
- Implement shared component usage
- Ensure consistent behavior across screens
- Add screen-specific configuration options

### Phase 5: Polish and Optimization
- Performance optimization and caching improvements
- Enhanced error handling and user feedback
- Accessibility improvements
- Comprehensive testing and bug fixes