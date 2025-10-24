import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/location_search_state.dart';
export 'location_search_manager_impl.dart';
/// Abstract interface for location search management
abstract class LocationSearchManager extends ChangeNotifier {
  /// Current search state
  LocationSearchState get state;
  
  /// Current suggestions list
  List<SearchSuggestion> get suggestions;
  
  /// Whether search is currently loading
  bool get isLoading;
  
  /// Current error message if any
  String? get errorMessage;
  
  /// Search for addresses with debouncing
  Future<void> searchAddress(String query);
  
  /// Select a suggestion from the list
  void selectSuggestion(SearchSuggestion suggestion);
  
  /// Clear current suggestions and reset state
  void clearSuggestions();
  
  /// Cancel any pending search requests
  void cancelPendingRequests();
  
  /// Reverse geocode coordinates to get address
  Future<SearchSuggestion?> reverseGeocode(LatLng coordinates);
}

// Export the implementation
