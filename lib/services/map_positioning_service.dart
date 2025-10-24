import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';

/// Service for calculating optimal map positioning and zoom levels
class MapPositioningService {
  static const double _earthRadius = 6371000; // meters
  
  /// Calculate optimal zoom level for a location type
  static double calculateOptimalZoom(LocationType locationType) {
    switch (locationType) {
      case LocationType.country:
        return 5.0;
      case LocationType.state:
        return 7.0;
      case LocationType.city:
        return 11.0;
      case LocationType.district:
        return 13.0;
      case LocationType.street:
        return 15.0;
      case LocationType.building:
        return 17.0;
      case LocationType.coordinate:
        return 15.0;
      case LocationType.unknown:
        return 12.0;
    }
  }
  
  /// Determine location type from search suggestion
  static LocationType determineLocationType(SearchSuggestion suggestion) {
    final displayName = suggestion.displayName.toLowerCase();
    
    // Check for coordinate pattern
    if (_isCoordinateString(displayName)) {
      return LocationType.coordinate;
    }
    
    // Check for building/address patterns
    if (_containsStreetNumber(displayName)) {
      return LocationType.building;
    }
    
    // Check for street patterns
    if (_containsStreetKeywords(displayName)) {
      return LocationType.street;
    }
    
    // Check for city patterns
    if (suggestion.city != null) {
      return LocationType.city;
    }
    
    // Default based on importance score
    final importance = suggestion.importance ?? 0.5;
    if (importance > 0.8) return LocationType.city;
    if (importance > 0.6) return LocationType.district;
    if (importance > 0.4) return LocationType.street;
    
    return LocationType.unknown;
  }
  
  /// Calculate bounds for multiple locations
  static LatLngBounds calculateBounds(List<LatLng> positions) {
    if (positions.isEmpty) {
      throw ArgumentError('Positions list cannot be empty');
    }
    
    if (positions.length == 1) {
      // For single point, create small bounds around it
      final point = positions.first;
      const offset = 0.001; // ~100m
      return LatLngBounds(
        LatLng(point.latitude - offset, point.longitude - offset),
        LatLng(point.latitude + offset, point.longitude + offset),
      );
    }
    
    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;
    
    for (final position in positions) {
      minLat = math.min(minLat, position.latitude);
      maxLat = math.max(maxLat, position.latitude);
      minLng = math.min(minLng, position.longitude);
      maxLng = math.max(maxLng, position.longitude);
    }
    
    return LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
  }
  
  /// Calculate zoom level to fit bounds in viewport
  static double calculateZoomForBounds(
    LatLngBounds bounds,
    double viewportWidth,
    double viewportHeight, {
    double padding = 0.1,
  }) {
    const maxZoom = 18.0;
    const minZoom = 1.0;
    
    final latDiff = bounds.north - bounds.south;
    final lngDiff = bounds.east - bounds.west;
    
    // Add padding
    final paddedLatDiff = latDiff * (1 + padding * 2);
    final paddedLngDiff = lngDiff * (1 + padding * 2);
    
    // Calculate zoom based on latitude difference
    final latZoom = _calculateZoomFromLatDiff(paddedLatDiff, viewportHeight);
    
    // Calculate zoom based on longitude difference
    final lngZoom = _calculateZoomFromLngDiff(
      paddedLngDiff, 
      viewportWidth,
      (bounds.north + bounds.south) / 2, // center latitude
    );
    
    // Use the more restrictive (lower) zoom level
    final zoom = math.min(latZoom, lngZoom);
    
    return math.max(minZoom, math.min(maxZoom, zoom));
  }
  
  /// Calculate distance between two points in meters
  static double calculateDistance(LatLng point1, LatLng point2) {
    final lat1Rad = point1.latitude * math.pi / 180;
    final lat2Rad = point2.latitude * math.pi / 180;
    final deltaLatRad = (point2.latitude - point1.latitude) * math.pi / 180;
    final deltaLngRad = (point2.longitude - point1.longitude) * math.pi / 180;
    
    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return _earthRadius * c;
  }
  
  /// Get center point of multiple locations
  static LatLng calculateCenter(List<LatLng> positions) {
    if (positions.isEmpty) {
      throw ArgumentError('Positions list cannot be empty');
    }
    
    if (positions.length == 1) {
      return positions.first;
    }
    
    double totalLat = 0;
    double totalLng = 0;
    
    for (final position in positions) {
      totalLat += position.latitude;
      totalLng += position.longitude;
    }
    
    return LatLng(
      totalLat / positions.length,
      totalLng / positions.length,
    );
  }
  
  /// Create smooth map transition parameters
  static MapTransition createSmoothTransition(
    LatLng targetPosition,
    double targetZoom, {
    Duration duration = const Duration(milliseconds: 500),
    Curve curve = Curves.easeInOut,
  }) {
    return MapTransition(
      center: targetPosition,
      zoom: targetZoom,
      duration: duration,
      curve: curve,
    );
  }
  
  /// Calculate viewport bounds for current map view
  static LatLngBounds calculateViewportBounds(
    LatLng center,
    double zoom,
    double viewportWidth,
    double viewportHeight,
  ) {
    // Simplified calculation - in production use proper map projection
    final metersPerPixel = _calculateMetersPerPixel(center.latitude, zoom);
    
    final halfWidthMeters = (viewportWidth / 2) * metersPerPixel;
    final halfHeightMeters = (viewportHeight / 2) * metersPerPixel;
    
    // Convert meters to degrees (approximate)
    final latOffset = halfHeightMeters / 111320; // meters per degree latitude
    final lngOffset = halfWidthMeters / (111320 * math.cos(center.latitude * math.pi / 180));
    
    return LatLngBounds(
      LatLng(center.latitude - latOffset, center.longitude - lngOffset),
      LatLng(center.latitude + latOffset, center.longitude + lngOffset),
    );
  }
  
  // Helper methods
  
  static bool _isCoordinateString(String text) {
    final coordPattern = RegExp(r'^-?\d+\.?\d*\s*,\s*-?\d+\.?\d*$');
    return coordPattern.hasMatch(text);
  }
  
  static bool _containsStreetNumber(String text) {
    final numberPattern = RegExp(r'\b\d+\b');
    return numberPattern.hasMatch(text);
  }
  
  static bool _containsStreetKeywords(String text) {
    final streetKeywords = [
      'street', 'st', 'avenue', 'ave', 'road', 'rd', 'boulevard', 'blvd',
      'lane', 'ln', 'drive', 'dr', 'way', 'place', 'pl', 'court', 'ct',
      'улица', 'ул', 'проспект', 'пр', 'переулок', 'пер', 'бульвар', 'б-р'
    ];
    
    return streetKeywords.any((keyword) => text.contains(keyword));
  }
  
  static double _calculateZoomFromLatDiff(double latDiff, double viewportHeight) {
    // 360 degrees latitude at zoom 0 fits in 256 pixels
    const basePixelsPerDegree = 256 / 360;
    final pixelsPerDegree = basePixelsPerDegree * viewportHeight / 256;
    final requiredPixelsPerDegree = viewportHeight / latDiff;
    
    return math.log(requiredPixelsPerDegree / pixelsPerDegree) / math.ln2;
  }
  
  static double _calculateZoomFromLngDiff(
    double lngDiff, 
    double viewportWidth, 
    double centerLat,
  ) {
    // Adjust for latitude (longitude lines converge at poles)
    final adjustedLngDiff = lngDiff * math.cos(centerLat * math.pi / 180);
    
    const basePixelsPerDegree = 256 / 360;
    final pixelsPerDegree = basePixelsPerDegree * viewportWidth / 256;
    final requiredPixelsPerDegree = viewportWidth / adjustedLngDiff;
    
    return math.log(requiredPixelsPerDegree / pixelsPerDegree) / math.ln2;
  }
  
  static double _calculateMetersPerPixel(double latitude, double zoom) {
    // Meters per pixel at given latitude and zoom level
    final latRad = latitude * math.pi / 180;
    return 156543.03392 * math.cos(latRad) / math.pow(2, zoom);
  }
}

/// Types of locations for zoom level optimization
enum LocationType {
  country,
  state,
  city,
  district,
  street,
  building,
  coordinate,
  unknown,
}

/// Map transition configuration
class MapTransition {
  final LatLng center;
  final double zoom;
  final Duration duration;
  final Curve curve;
  
  const MapTransition({
    required this.center,
    required this.zoom,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOut,
  });
}

/// Map viewport configuration
class MapViewport {
  final LatLng center;
  final double zoom;
  final LatLngBounds bounds;
  final double width;
  final double height;
  
  const MapViewport({
    required this.center,
    required this.zoom,
    required this.bounds,
    required this.width,
    required this.height,
  });
  
  /// Check if a point is visible in this viewport
  bool contains(LatLng point) {
    return bounds.contains(point);
  }
  
  /// Get distance from center to a point
  double distanceToCenter(LatLng point) {
    return MapPositioningService.calculateDistance(center, point);
  }
}

/// Utility class for common map positioning operations
class MapPositioningUtils {
  /// Fit map to show all search results
  static MapTransition fitSearchResults(
    List<SearchSuggestion> suggestions,
    double viewportWidth,
    double viewportHeight,
  ) {
    if (suggestions.isEmpty) {
      throw ArgumentError('Suggestions list cannot be empty');
    }
    
    if (suggestions.length == 1) {
      final suggestion = suggestions.first;
      final locationType = MapPositioningService.determineLocationType(suggestion);
      final zoom = MapPositioningService.calculateOptimalZoom(locationType);
      
      return MapTransition(
        center: suggestion.coordinates,
        zoom: zoom,
      );
    }
    
    final positions = suggestions.map((s) => s.coordinates).toList();
    final bounds = MapPositioningService.calculateBounds(positions);
    final center = MapPositioningService.calculateCenter(positions);
    final zoom = MapPositioningService.calculateZoomForBounds(
      bounds,
      viewportWidth,
      viewportHeight,
    );
    
    return MapTransition(
      center: center,
      zoom: zoom,
    );
  }
  
  /// Create transition to focus on specific suggestion
  static MapTransition focusOnSuggestion(SearchSuggestion suggestion) {
    final locationType = MapPositioningService.determineLocationType(suggestion);
    final zoom = MapPositioningService.calculateOptimalZoom(locationType);
    
    return MapTransition(
      center: suggestion.coordinates,
      zoom: zoom,
    );
  }
  
  /// Create transition to show area around point
  static MapTransition showAreaAround(
    LatLng center,
    double radiusMeters,
    double viewportWidth,
    double viewportHeight,
  ) {
    // Create bounds based on radius
    const metersPerDegree = 111320.0;
    final latOffset = radiusMeters / metersPerDegree;
    final lngOffset = radiusMeters / (metersPerDegree * 
        math.cos(center.latitude * math.pi / 180));
    
    final bounds = LatLngBounds(
      LatLng(center.latitude - latOffset, center.longitude - lngOffset),
      LatLng(center.latitude + latOffset, center.longitude + lngOffset),
    );
    
    final zoom = MapPositioningService.calculateZoomForBounds(
      bounds,
      viewportWidth,
      viewportHeight,
      padding: 0.2, // 20% padding
    );
    
    return MapTransition(
      center: center,
      zoom: zoom,
    );
  }
}