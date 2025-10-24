import 'package:latlong2/latlong.dart';

/// Represents a search suggestion with location data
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

  /// Validates if coordinates are within valid ranges
  static bool isValidCoordinate(double latitude, double longitude) {
    return latitude >= -90.0 && 
           latitude <= 90.0 && 
           longitude >= -180.0 && 
           longitude <= 180.0;
  }

  /// Creates SearchSuggestion with coordinate validation
  factory SearchSuggestion.validated({
    required String displayName,
    required String address,
    required double latitude,
    required double longitude,
    String? city,
    String? country,
    double? importance,
    DateTime? timestamp,
  }) {
    if (!isValidCoordinate(latitude, longitude)) {
      throw ArgumentError(
        'Invalid coordinates: lat=$latitude, lon=$longitude. '
        'Latitude must be between -90 and 90, longitude between -180 and 180.'
      );
    }

    return SearchSuggestion(
      displayName: displayName,
      address: address,
      coordinates: LatLng(latitude, longitude),
      city: city,
      country: country,
      importance: importance,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  /// Creates SearchSuggestion from JSON data
  factory SearchSuggestion.fromJson(Map<String, dynamic> json) {
    final lat = double.tryParse(json['lat']?.toString() ?? '');
    final lon = double.tryParse(json['lon']?.toString() ?? '');
    
    if (lat == null || lon == null) {
      throw FormatException('Invalid coordinate data in JSON: ${json.toString()}');
    }

    return SearchSuggestion.validated(
      displayName: json['display_name']?.toString() ?? '',
      address: json['address']?.toString() ?? json['display_name']?.toString() ?? '',
      latitude: lat,
      longitude: lon,
      city: json['city']?.toString(),
      country: json['country']?.toString(),
      importance: double.tryParse(json['importance']?.toString() ?? ''),
      timestamp: json['timestamp'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'])
        : DateTime.now(),
    );
  }

  /// Converts SearchSuggestion to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'display_name': displayName,
      'address': address,
      'lat': coordinates.latitude.toString(),
      'lon': coordinates.longitude.toString(),
      'city': city,
      'country': country,
      'importance': importance?.toString(),
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  /// Creates a copy with updated fields
  SearchSuggestion copyWith({
    String? displayName,
    String? address,
    LatLng? coordinates,
    String? city,
    String? country,
    double? importance,
    DateTime? timestamp,
  }) {
    return SearchSuggestion(
      displayName: displayName ?? this.displayName,
      address: address ?? this.address,
      coordinates: coordinates ?? this.coordinates,
      city: city ?? this.city,
      country: country ?? this.country,
      importance: importance ?? this.importance,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchSuggestion &&
        other.displayName == displayName &&
        other.address == address &&
        other.coordinates == coordinates &&
        other.city == city &&
        other.country == country &&
        other.importance == importance;
  }

  @override
  int get hashCode {
    return Object.hash(
      displayName,
      address,
      coordinates,
      city,
      country,
      importance,
    );
  }

  @override
  String toString() {
    return 'SearchSuggestion(displayName: $displayName, coordinates: $coordinates)';
  }
}