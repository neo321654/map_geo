import 'dart:math' as math;
import 'package:latlong2/latlong.dart';



/// Service for managing event location filters
class EventFilterService {
  // In a real app, this would use SharedPreferences, SQLite, or a backend API
  static EventLocationFilter? _currentFilter;
  
  /// Save location filter to persistent storage
  Future<void> saveLocationFilter(EventLocationFilter filter) async {
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 300));
    
    _currentFilter = filter;
  }
  
  /// Get current location filter from persistent storage
  Future<EventLocationFilter?> getLocationFilter() async {
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 200));
    
    return _currentFilter;
  }
  
  /// Clear location filter
  Future<void> clearLocationFilter() async {
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 200));
    
    _currentFilter = null;
  }
  
  /// Check if location filter is active
  Future<bool> hasLocationFilter() async {
    final filter = await getLocationFilter();
    return filter != null;
  }
  
  /// Check if a location matches the current filter
  Future<bool> matchesLocationFilter(LatLng eventLocation) async {
    final filter = await getLocationFilter();
    if (filter == null) return true; // No filter means all locations match
    
    final distance = _calculateDistance(filter.center, eventLocation);
    return distance <= filter.radiusKm * 1000; // Convert km to meters
  }
  
  /// Get events within filter radius (mock implementation)
  Future<List<EventLocation>> getFilteredEvents() async {
    final filter = await getLocationFilter();
    if (filter == null) return _getAllEvents();
    
    final allEvents = await _getAllEvents();
    return allEvents.where((event) {
      final distance = _calculateDistance(filter.center, event.coordinates);
      return distance <= filter.radiusKm * 1000;
    }).toList();
  }
  
  /// Get distance from filter center to a location
  Future<double?> getDistanceFromFilterCenter(LatLng location) async {
    final filter = await getLocationFilter();
    if (filter == null) return null;
    
    return _calculateDistance(filter.center, location);
  }
  
  /// Update filter radius without changing location
  Future<void> updateFilterRadius(double radiusKm) async {
    final currentFilter = await getLocationFilter();
    if (currentFilter == null) return;
    
    final updatedFilter = currentFilter.copyWith(radiusKm: radiusKm);
    await saveLocationFilter(updatedFilter);
  }
  
  /// Get filter statistics
  Future<FilterStats> getFilterStats() async {
    final filter = await getLocationFilter();
    if (filter == null) {
      return const FilterStats(
        totalEvents: 0,
        filteredEvents: 0,
        averageDistance: 0,
      );
    }
    
    final allEvents = await _getAllEvents();
    final filteredEvents = await getFilteredEvents();
    
    double totalDistance = 0;
    for (final event in filteredEvents) {
      totalDistance += _calculateDistance(filter.center, event.coordinates);
    }
    
    final double averageDistance = filteredEvents.isNotEmpty
        ? totalDistance / filteredEvents.length 
        : 0;
    
    return FilterStats(
      totalEvents: allEvents.length,
      filteredEvents: filteredEvents.length,
      averageDistance: averageDistance,
    );
  }
  
  // Mock data and helper methods
  
  Future<List<EventLocation>> _getAllEvents() async {
    // Mock events data - in a real app, this would come from an API
    return [
      EventLocation(
        id: '1',
        name: 'Tech Conference 2024',
        coordinates: const LatLng(55.7558, 37.6173), // Moscow
        address: 'Red Square, Moscow',
      ),
      EventLocation(
        id: '2',
        name: 'Art Exhibition',
        coordinates: const LatLng(55.7522, 37.6156), // Near Moscow
        address: 'Tretyakov Gallery, Moscow',
      ),
      EventLocation(
        id: '3',
        name: 'Music Festival',
        coordinates: const LatLng(59.9311, 30.3609), // St. Petersburg
        address: 'Palace Square, St. Petersburg',
      ),
    ];
  }
  
  double _calculateDistance(LatLng point1, LatLng point2) {
    // Haversine formula for calculating distance between two points
    const double earthRadius = 6371000; // meters
    
    final lat1Rad = point1.latitude * (math.pi / 180);
    final lat2Rad = point2.latitude * (math.pi / 180);
    final deltaLatRad = (point2.latitude - point1.latitude) * (math.pi / 180);
    final deltaLngRad = (point2.longitude - point1.longitude) * (math.pi / 180);
    
    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }
}

/// Event location filter configuration
class EventLocationFilter {
  final LatLng center;
  final double radiusKm;
  final String? address;
  final String? city;
  final String? country;
  final DateTime? createdAt;
  
  const EventLocationFilter({
    required this.center,
    required this.radiusKm,
    this.address,
    this.city,
    this.country,
    this.createdAt,
  });
  
  /// Create a copy with updated fields
  EventLocationFilter copyWith({
    LatLng? center,
    double? radiusKm,
    String? address,
    String? city,
    String? country,
    DateTime? createdAt,
  }) {
    return EventLocationFilter(
      center: center ?? this.center,
      radiusKm: radiusKm ?? this.radiusKm,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  
  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'centerLat': center.latitude,
      'centerLng': center.longitude,
      'radiusKm': radiusKm,
      'address': address,
      'city': city,
      'country': country,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }
  
  /// Create from JSON
  factory EventLocationFilter.fromJson(Map<String, dynamic> json) {
    return EventLocationFilter(
      center: LatLng(
        json['centerLat'] as double,
        json['centerLng'] as double,
      ),
      radiusKm: json['radiusKm'] as double,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int)
          : null,
    );
  }
  
  @override
  String toString() {
    return 'EventLocationFilter(center: $center, radius: ${radiusKm}km)';
  }
}

/// Mock event location model
class EventLocation {
  final String id;
  final String name;
  final LatLng coordinates;
  final String? address;
  final DateTime? eventDate;
  
  const EventLocation({
    required this.id,
    required this.name,
    required this.coordinates,
    this.address,
    this.eventDate,
  });
  
  /// Calculate distance from this event to a point
  double distanceTo(LatLng point) {
    const double earthRadius = 6371000; // meters
    
    final lat1Rad = coordinates.latitude * (math.pi / 180);
    final lat2Rad = point.latitude * (math.pi / 180);
    final deltaLatRad = (point.latitude - coordinates.latitude) * (math.pi / 180);
    final deltaLngRad = (point.longitude - coordinates.longitude) * (math.pi / 180);
    
    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }
}

/// Filter statistics
class FilterStats {
  final int totalEvents;
  final int filteredEvents;
  final double averageDistance;
  
  const FilterStats({
    required this.totalEvents,
    required this.filteredEvents,
    required this.averageDistance,
  });
  
  /// Get filter efficiency (percentage of events that match)
  double get efficiency => totalEvents > 0 ? filteredEvents / totalEvents : 0;
  
  /// Get events excluded by filter
  int get excludedEvents => totalEvents - filteredEvents;
}