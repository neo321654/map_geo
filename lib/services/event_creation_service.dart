import 'package:latlong2/latlong.dart';

/// Service for managing event creation and validation
class EventCreationService {
  /// Validate event location before saving
  Future<void> validateEventLocation(EventLocationData location) async {
    // Simulate async validation
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Basic validation rules
    if (!_isValidCoordinate(location.coordinates)) {
      throw EventValidationException('Invalid coordinates provided');
    }
    
    // Check if location is in a restricted area (mock validation)
    if (_isRestrictedArea(location.coordinates)) {
      throw EventValidationException('Events are not allowed in this area');
    }
    
    // Validate venue name if provided
    if (location.venueName != null && location.venueName!.trim().isEmpty) {
      throw EventValidationException('Venue name cannot be empty');
    }
    
    // Additional validation for indoor events
    if (location.isIndoorEvent && location.venueName == null) {
      throw EventValidationException('Indoor events must have a venue name');
    }
  }
  
  /// Save event with location data
  Future<String> createEvent(EventCreationData eventData) async {
    // Validate location if provided
    if (eventData.location != null) {
      await validateEventLocation(eventData.location!);
    }
    
    // Simulate event creation
    await Future.delayed(const Duration(seconds: 1));
    
    // Return mock event ID
    return 'event_${DateTime.now().millisecondsSinceEpoch}';
  }
  
  /// Get suggested venues near a location
  Future<List<VenueSuggestion>> getSuggestedVenues(LatLng location) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Return mock venue suggestions
    return [
      VenueSuggestion(
        name: 'Conference Center',
        address: 'Near selected location',
        coordinates: LatLng(
          location.latitude + 0.001,
          location.longitude + 0.001,
        ),
        venueType: VenueType.conference,
        capacity: 200,
      ),
      VenueSuggestion(
        name: 'Community Hall',
        address: 'Community center nearby',
        coordinates: LatLng(
          location.latitude - 0.001,
          location.longitude + 0.001,
        ),
        venueType: VenueType.community,
        capacity: 100,
      ),
      VenueSuggestion(
        name: 'Outdoor Park',
        address: 'Public park area',
        coordinates: LatLng(
          location.latitude + 0.002,
          location.longitude - 0.001,
        ),
        venueType: VenueType.outdoor,
        capacity: 500,
      ),
    ];
  }
  
  /// Check if location has accessibility features
  Future<AccessibilityInfo> getAccessibilityInfo(LatLng location) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 600));
    
    // Return mock accessibility info
    return const AccessibilityInfo(
      wheelchairAccessible: true,
      publicTransportNearby: true,
      parkingAvailable: true,
      accessibilityNotes: 'Wheelchair ramps available, elevator access',
    );
  }
  
  /// Get location-based event recommendations
  Future<List<EventRecommendation>> getLocationRecommendations(
    LatLng location,
  ) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 700));
    
    return [
      const EventRecommendation(
        type: 'Consider indoor backup',
        reason: 'Weather can be unpredictable in this area',
        priority: RecommendationPriority.medium,
      ),
      const EventRecommendation(
        type: 'Check local regulations',
        reason: 'This area may require permits for public events',
        priority: RecommendationPriority.high,
      ),
      const EventRecommendation(
        type: 'Public transport access',
        reason: 'Good public transport connections available',
        priority: RecommendationPriority.low,
      ),
    ];
  }
  
  /// Validate event timing for location
  Future<void> validateEventTiming(
    LatLng location,
    DateTime startTime,
    DateTime endTime,
  ) async {
    // Simulate validation
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Check for conflicts (mock)
    if (_hasTimeConflict(location, startTime, endTime)) {
      throw EventValidationException(
        'Another event is scheduled at this location during the selected time'
      );
    }
    
    // Check local regulations (mock)
    if (_violatesLocalRegulations(location, startTime, endTime)) {
      throw EventValidationException(
        'Event timing violates local noise regulations'
      );
    }
  }
  
  // Helper methods
  
  bool _isValidCoordinate(LatLng coordinates) {
    return coordinates.latitude >= -90 && 
           coordinates.latitude <= 90 &&
           coordinates.longitude >= -180 && 
           coordinates.longitude <= 180;
  }
  
  bool _isRestrictedArea(LatLng coordinates) {
    // Mock restricted areas (e.g., military zones, private property)
    // In a real app, this would check against a database or API
    return false;
  }
  
  bool _hasTimeConflict(LatLng location, DateTime start, DateTime end) {
    // Mock conflict checking
    return false;
  }
  
  bool _violatesLocalRegulations(LatLng location, DateTime start, DateTime end) {
    // Mock regulation checking (e.g., noise ordinances)
    final hour = start.hour;
    return hour < 8 || hour > 22; // No events before 8 AM or after 10 PM
  }
}

/// Event location data model
class EventLocationData {
  final LatLng coordinates;
  final String? address;
  final String? city;
  final String? country;
  final String? venueName;
  final String? venueDescription;
  final bool isIndoorEvent;
  final VenueType? venueType;
  final int? capacity;
  
  const EventLocationData({
    required this.coordinates,
    this.address,
    this.city,
    this.country,
    this.venueName,
    this.venueDescription,
    this.isIndoorEvent = false,
    this.venueType,
    this.capacity,
  });
  
  /// Create a copy with updated fields
  EventLocationData copyWith({
    LatLng? coordinates,
    String? address,
    String? city,
    String? country,
    String? venueName,
    String? venueDescription,
    bool? isIndoorEvent,
    VenueType? venueType,
    int? capacity,
  }) {
    return EventLocationData(
      coordinates: coordinates ?? this.coordinates,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      venueName: venueName ?? this.venueName,
      venueDescription: venueDescription ?? this.venueDescription,
      isIndoorEvent: isIndoorEvent ?? this.isIndoorEvent,
      venueType: venueType ?? this.venueType,
      capacity: capacity ?? this.capacity,
    );
  }
  
  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'latitude': coordinates.latitude,
      'longitude': coordinates.longitude,
      'address': address,
      'city': city,
      'country': country,
      'venueName': venueName,
      'venueDescription': venueDescription,
      'isIndoorEvent': isIndoorEvent,
      'venueType': venueType?.name,
      'capacity': capacity,
    };
  }
  
  /// Create from JSON
  factory EventLocationData.fromJson(Map<String, dynamic> json) {
    return EventLocationData(
      coordinates: LatLng(
        json['latitude'] as double,
        json['longitude'] as double,
      ),
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      venueName: json['venueName'] as String?,
      venueDescription: json['venueDescription'] as String?,
      isIndoorEvent: json['isIndoorEvent'] as bool? ?? false,
      venueType: json['venueType'] != null 
          ? VenueType.values.firstWhere(
              (e) => e.name == json['venueType'],
              orElse: () => VenueType.other,
            )
          : null,
      capacity: json['capacity'] as int?,
    );
  }
}

/// Event creation data model
class EventCreationData {
  final String? title;
  final String? description;
  final DateTime? startTime;
  final DateTime? endTime;
  final EventLocationData? location;
  final String? category;
  
  const EventCreationData({
    this.title,
    this.description,
    this.startTime,
    this.endTime,
    this.location,
    this.category,
  });
}

/// Venue suggestion model
class VenueSuggestion {
  final String name;
  final String address;
  final LatLng coordinates;
  final VenueType venueType;
  final int? capacity;
  final double? rating;
  final List<String>? amenities;
  
  const VenueSuggestion({
    required this.name,
    required this.address,
    required this.coordinates,
    required this.venueType,
    this.capacity,
    this.rating,
    this.amenities,
  });
}

/// Venue types
enum VenueType {
  conference,
  community,
  outdoor,
  restaurant,
  hotel,
  theater,
  sports,
  other,
}

/// Accessibility information
class AccessibilityInfo {
  final bool wheelchairAccessible;
  final bool publicTransportNearby;
  final bool parkingAvailable;
  final String? accessibilityNotes;
  
  const AccessibilityInfo({
    required this.wheelchairAccessible,
    required this.publicTransportNearby,
    required this.parkingAvailable,
    this.accessibilityNotes,
  });
}

/// Event recommendation
class EventRecommendation {
  final String type;
  final String reason;
  final RecommendationPriority priority;
  
  const EventRecommendation({
    required this.type,
    required this.reason,
    required this.priority,
  });
}

/// Recommendation priority levels
enum RecommendationPriority {
  low,
  medium,
  high,
}

/// Event validation exception
class EventValidationException implements Exception {
  final String message;
  
  const EventValidationException(this.message);
  
  @override
  String toString() => 'EventValidationException: $message';
}