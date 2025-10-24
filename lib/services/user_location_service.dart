
import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';

/// Service for managing user location data
class UserLocationService {
  // In a real app, this would use SharedPreferences, SQLite, or a backend API
  static final Map<String, UserLocationData> _locationCache = {};
  
  /// Save user location to persistent storage
  Future<void> saveUserLocation(
    LatLng location, {
    SearchSuggestion? suggestion,
    bool isHomeLocation = false,
  }) async {
    final key = isHomeLocation ? 'home_location' : 'user_location';
    
    final locationData = UserLocationData(
      coordinates: location,
      address: suggestion?.displayName,
      city: suggestion?.city,
      country: suggestion?.country,
      lastUpdated: DateTime.now(),
      isHomeLocation: isHomeLocation,
    );
    
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 500));
    
    _locationCache[key] = locationData;
  }
  
  /// Get user location from persistent storage
  Future<UserLocationData?> getUserLocation({
    bool isHomeLocation = false,
  }) async {
    final key = isHomeLocation ? 'home_location' : 'user_location';
    
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 200));
    
    return _locationCache[key];
  }
  
  /// Get current device location (requires location permissions)
  Future<LatLng?> getCurrentLocation() async {
    // Simulate getting current location
    // In a real app, use geolocator package or similar
    await Future.delayed(const Duration(seconds: 2));
    
    // Return mock current location (Moscow)
    return const LatLng(55.7558, 37.6173);
  }
  
  /// Check if user has set a location
  Future<bool> hasUserLocation({bool isHomeLocation = false}) async {
    final locationData = await getUserLocation(isHomeLocation: isHomeLocation);
    return locationData != null;
  }
  
  /// Clear user location
  Future<void> clearUserLocation({bool isHomeLocation = false}) async {
    final key = isHomeLocation ? 'home_location' : 'user_location';
    
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 200));
    
    _locationCache.remove(key);
  }
  
  /// Get distance from user location to a point
  Future<double?> getDistanceFromUserLocation(
    LatLng targetLocation, {
    bool useHomeLocation = false,
  }) async {
    final userLocationData = await getUserLocation(isHomeLocation: useHomeLocation);
    if (userLocationData == null) return null;
    
    return _calculateDistance(userLocationData.coordinates, targetLocation);
  }
  
  /// Check if a location is within radius of user location
  Future<bool> isWithinRadius(
    LatLng targetLocation,
    double radiusKm, {
    bool useHomeLocation = false,
  }) async {
    final distance = await getDistanceFromUserLocation(
      targetLocation,
      useHomeLocation: useHomeLocation,
    );
    
    return distance != null && distance <= radiusKm * 1000; // Convert km to meters
  }
  
  /// Get user's preferred location (home if set, otherwise regular location)
  Future<UserLocationData?> getPreferredLocation() async {
    final homeLocation = await getUserLocation(isHomeLocation: true);
    if (homeLocation != null) return homeLocation;
    
    return getUserLocation(isHomeLocation: false);
  }
  
  /// Update location address without changing coordinates
  Future<void> updateLocationAddress(
    String address, {
    bool isHomeLocation = false,
  }) async {
    final existingData = await getUserLocation(isHomeLocation: isHomeLocation);
    if (existingData == null) return;
    
    final updatedData = existingData.copyWith(
      address: address,
      lastUpdated: DateTime.now(),
    );
    
    final key = isHomeLocation ? 'home_location' : 'user_location';
    _locationCache[key] = updatedData;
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

/// User location data model
class UserLocationData {
  final LatLng coordinates;
  final String? address;
  final String? city;
  final String? country;
  final DateTime? lastUpdated;
  final bool isHomeLocation;
  
  const UserLocationData({
    required this.coordinates,
    this.address,
    this.city,
    this.country,
    this.lastUpdated,
    this.isHomeLocation = false,
  });
  
  /// Create a copy with updated fields
  UserLocationData copyWith({
    LatLng? coordinates,
    String? address,
    String? city,
    String? country,
    DateTime? lastUpdated,
    bool? isHomeLocation,
  }) {
    return UserLocationData(
      coordinates: coordinates ?? this.coordinates,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isHomeLocation: isHomeLocation ?? this.isHomeLocation,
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
      'lastUpdated': lastUpdated?.millisecondsSinceEpoch,
      'isHomeLocation': isHomeLocation,
    };
  }
  
  /// Create from JSON
  factory UserLocationData.fromJson(Map<String, dynamic> json) {
    return UserLocationData(
      coordinates: LatLng(
        json['latitude'] as double,
        json['longitude'] as double,
      ),
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastUpdated'] as int)
          : null,
      isHomeLocation: json['isHomeLocation'] as bool? ?? false,
    );
  }
  
  @override
  String toString() {
    return 'UserLocationData(coordinates: $coordinates, address: $address)';
  }
}