import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

/// Service for parsing various coordinate formats
class CoordinateParser {
  /// Parse coordinate string and return LatLng if valid
  static LatLng? parseCoordinates(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    
    // Try different coordinate formats
    LatLng? result;
    
    // Decimal degrees (DD)
    result = _parseDecimalDegrees(trimmed);
    if (result != null) return result;
    
    // Degrees, minutes, seconds (DMS)
    result = _parseDMS(trimmed);
    if (result != null) return result;
    
    // Degrees and decimal minutes (DDM)
    result = _parseDDM(trimmed);
    if (result != null) return result;
    
    // UTM coordinates
    result = _parseUTM(trimmed);
    if (result != null) return result;
    
    // MGRS coordinates
    result = _parseMGRS(trimmed);
    if (result != null) return result;
    
    return null;
  }
  
  /// Format coordinates in specified format
  static String formatCoordinates(
    LatLng coordinates, 
    CoordinateFormat format, {
    int precision = 5,
  }) {
    switch (format) {
      case CoordinateFormat.decimalDegrees:
        return _formatDecimalDegrees(coordinates, precision);
      case CoordinateFormat.degreesMinutesSeconds:
        return _formatDMS(coordinates);
      case CoordinateFormat.degreesDecimalMinutes:
        return _formatDDM(coordinates, precision);
      case CoordinateFormat.utm:
        return _formatUTM(coordinates);
      case CoordinateFormat.mgrs:
        return _formatMGRS(coordinates);
    }
  }
  
  /// Validate coordinate values
  static bool isValidCoordinate(double latitude, double longitude) {
    return latitude >= -90.0 && 
           latitude <= 90.0 && 
           longitude >= -180.0 && 
           longitude <= 180.0;
  }
  
  /// Get coordinate format from string
  static CoordinateFormat? detectFormat(String input) {
    final trimmed = input.trim();
    
    if (_isDecimalDegrees(trimmed)) return CoordinateFormat.decimalDegrees;
    if (_isDMS(trimmed)) return CoordinateFormat.degreesMinutesSeconds;
    if (_isDDM(trimmed)) return CoordinateFormat.degreesDecimalMinutes;
    if (_isUTM(trimmed)) return CoordinateFormat.utm;
    if (_isMGRS(trimmed)) return CoordinateFormat.mgrs;
    
    return null;
  }
  
  /// Parse decimal degrees format (e.g., "55.7558, 37.6173" or "55.7558° N, 37.6173° E")
  static LatLng? _parseDecimalDegrees(String input) {
    // Remove degree symbols and cardinal directions
    String cleaned = input
        .replaceAll('°', '')
        .replaceAll(RegExp(r'[NSEW]', caseSensitive: false), '')
        .trim();
    
    // Split by comma, semicolon, or space
    final parts = cleaned.split(RegExp(r'[,;\s]+'));
    if (parts.length != 2) return null;
    
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    
    if (lat == null || lng == null) return null;
    if (!isValidCoordinate(lat, lng)) return null;
    
    // Handle cardinal directions in original input
    double finalLat = lat;
    double finalLng = lng;
    
    if (input.toUpperCase().contains('S')) finalLat = -finalLat.abs();
    if (input.toUpperCase().contains('W')) finalLng = -finalLng.abs();
    
    return LatLng(finalLat, finalLng);
  }
  
  /// Parse DMS format (e.g., "55°45'21"N, 37°37'02"E")
  static LatLng? _parseDMS(String input) {
    final dmsPattern = RegExp(
      r'(\d+)[°\s]+(\d+)[\x27\s]+(\d+(?:\.\d+)?)["\s]*([NSEW]?)',
      caseSensitive: false,
    );
    
    final matches = dmsPattern.allMatches(input).toList();
    if (matches.length != 2) return null;
    
    final lat = _dmsToDecimal(matches[0]);
    final lng = _dmsToDecimal(matches[1]);
    
    if (lat == null || lng == null) return null;
    if (!isValidCoordinate(lat, lng)) return null;
    
    return LatLng(lat, lng);
  }
  
  /// Parse DDM format (e.g., "55°45.35'N, 37°37.04'E")
  static LatLng? _parseDDM(String input) {
    final ddmPattern = RegExp(
      r'(\d+)[°\s]+(\d+(?:\.\d+)?)[\x27\s]*([NSEW]?)',
      caseSensitive: false,
    );
    
    final matches = ddmPattern.allMatches(input).toList();
    if (matches.length != 2) return null;
    
    final lat = _ddmToDecimal(matches[0]);
    final lng = _ddmToDecimal(matches[1]);
    
    if (lat == null || lng == null) return null;
    if (!isValidCoordinate(lat, lng)) return null;
    
    return LatLng(lat, lng);
  }
  
  /// Parse UTM format (simplified implementation)
  static LatLng? _parseUTM(String input) {
    final utmPattern = RegExp(
      r'(\d+)([A-Z])\s+(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)',
      caseSensitive: false,
    );
    
    final match = utmPattern.firstMatch(input);
    if (match == null) return null;
    
    // This is a simplified UTM parser
    // In a real implementation, use a proper UTM conversion library
    return null; // Placeholder
  }
  
  /// Parse MGRS format (simplified implementation)
  static LatLng? _parseMGRS(String input) {
    final mgrsPattern = RegExp(
      r'(\d+)([A-Z])([A-Z]{2})(\d+)(\d+)',
      caseSensitive: false,
    );
    
    final match = mgrsPattern.firstMatch(input);
    if (match == null) return null;
    
    // This is a simplified MGRS parser
    // In a real implementation, use a proper MGRS conversion library
    return null; // Placeholder
  }
  
  /// Convert DMS match to decimal degrees
  static double? _dmsToDecimal(RegExpMatch match) {
    final degrees = int.tryParse(match.group(1) ?? '');
    final minutes = int.tryParse(match.group(2) ?? '');
    final seconds = double.tryParse(match.group(3) ?? '');
    final direction = match.group(4)?.toUpperCase();
    
    if (degrees == null || minutes == null || seconds == null) return null;
    
    double decimal = degrees + (minutes / 60.0) + (seconds / 3600.0);
    
    if (direction == 'S' || direction == 'W') {
      decimal = -decimal;
    }
    
    return decimal;
  }
  
  /// Convert DDM match to decimal degrees
  static double? _ddmToDecimal(RegExpMatch match) {
    final degrees = int.tryParse(match.group(1) ?? '');
    final minutes = double.tryParse(match.group(2) ?? '');
    final direction = match.group(3)?.toUpperCase();
    
    if (degrees == null || minutes == null) return null;
    
    double decimal = degrees + (minutes / 60.0);
    
    if (direction == 'S' || direction == 'W') {
      decimal = -decimal;
    }
    
    return decimal;
  }
  
  /// Format as decimal degrees
  static String _formatDecimalDegrees(LatLng coordinates, int precision) {
    return '${coordinates.latitude.toStringAsFixed(precision)}, '
           '${coordinates.longitude.toStringAsFixed(precision)}';
  }
  
  /// Format as DMS
  static String _formatDMS(LatLng coordinates) {
    final latDMS = _decimalToDMS(coordinates.latitude.abs());
    final lngDMS = _decimalToDMS(coordinates.longitude.abs());
    
    final latDir = coordinates.latitude >= 0 ? 'N' : 'S';
    final lngDir = coordinates.longitude >= 0 ? 'E' : 'W';
    
    return '${latDMS.degrees}°${latDMS.minutes}\'${latDMS.seconds.toStringAsFixed(2)}"$latDir, '
           '${lngDMS.degrees}°${lngDMS.minutes}\'${lngDMS.seconds.toStringAsFixed(2)}"$lngDir';
  }
  
  /// Format as DDM
  static String _formatDDM(LatLng coordinates, int precision) {
    final latDDM = _decimalToDDM(coordinates.latitude.abs());
    final lngDDM = _decimalToDDM(coordinates.longitude.abs());
    
    final latDir = coordinates.latitude >= 0 ? 'N' : 'S';
    final lngDir = coordinates.longitude >= 0 ? 'E' : 'W';
    
    return '${latDDM.degrees}°${latDDM.minutes.toStringAsFixed(precision)}\'$latDir, '
           '${lngDDM.degrees}°${lngDDM.minutes.toStringAsFixed(precision)}\'$lngDir';
  }
  
  /// Format as UTM (placeholder)
  static String _formatUTM(LatLng coordinates) {
    // Placeholder implementation
    return 'UTM: ${coordinates.latitude}, ${coordinates.longitude}';
  }
  
  /// Format as MGRS (placeholder)
  static String _formatMGRS(LatLng coordinates) {
    // Placeholder implementation
    return 'MGRS: ${coordinates.latitude}, ${coordinates.longitude}';
  }
  
  /// Convert decimal degrees to DMS
  static DMSCoordinate _decimalToDMS(double decimal) {
    final degrees = decimal.floor();
    final minutesDecimal = (decimal - degrees) * 60;
    final minutes = minutesDecimal.floor();
    final seconds = (minutesDecimal - minutes) * 60;
    
    return DMSCoordinate(degrees, minutes, seconds);
  }
  
  /// Convert decimal degrees to DDM
  static DDMCoordinate _decimalToDDM(double decimal) {
    final degrees = decimal.floor();
    final minutes = (decimal - degrees) * 60;
    
    return DDMCoordinate(degrees, minutes);
  }
  
  // Format detection helpers
  
  static bool _isDecimalDegrees(String input) {
    return RegExp(r'^-?\d+\.?\d*[°\s]*[NSEW]?\s*[,;\s]\s*-?\d+\.?\d*[°\s]*[NSEW]?$', 
                  caseSensitive: false).hasMatch(input);
  }
  
  static bool _isDMS(String input) {
    return RegExp(r'\d+[°\s]+\d+[\x27\s]+\d+(?:\.\d+)?["\s]*[NSEW]?',
                  caseSensitive: false).hasMatch(input);
  }
  
  static bool _isDDM(String input) {
    return RegExp(r'\d+[°\s]+\d+(?:\.\d+)?[\x27\s]*[NSEW]?',
                  caseSensitive: false).hasMatch(input);
  }
  
  static bool _isUTM(String input) {
    return RegExp(r'\d+[A-Z]\s+\d+(?:\.\d+)?\s+\d+(?:\.\d+)?', 
                  caseSensitive: false).hasMatch(input);
  }
  
  static bool _isMGRS(String input) {
    return RegExp(r'\d+[A-Z][A-Z]{2}\d+\d+', 
                  caseSensitive: false).hasMatch(input);
  }
}

/// Coordinate formats supported by the parser
enum CoordinateFormat {
  decimalDegrees,
  degreesMinutesSeconds,
  degreesDecimalMinutes,
  utm,
  mgrs,
}

/// DMS coordinate representation
class DMSCoordinate {
  final int degrees;
  final int minutes;
  final double seconds;
  
  const DMSCoordinate(this.degrees, this.minutes, this.seconds);
  
  @override
  String toString() => '${degrees}°${minutes}\'${seconds.toStringAsFixed(2)}"';
}

/// DDM coordinate representation
class DDMCoordinate {
  final int degrees;
  final double minutes;
  
  const DDMCoordinate(this.degrees, this.minutes);
  
  @override
  String toString() => '${degrees}°${minutes.toStringAsFixed(3)}\'';
}

/// Coordinate validation result
class CoordinateValidationResult {
  final bool isValid;
  final String? errorMessage;
  final LatLng? coordinates;
  final CoordinateFormat? detectedFormat;
  
  const CoordinateValidationResult({
    required this.isValid,
    this.errorMessage,
    this.coordinates,
    this.detectedFormat,
  });
  
  factory CoordinateValidationResult.valid(
    LatLng coordinates, 
    CoordinateFormat format,
  ) {
    return CoordinateValidationResult(
      isValid: true,
      coordinates: coordinates,
      detectedFormat: format,
    );
  }
  
  factory CoordinateValidationResult.invalid(String errorMessage) {
    return CoordinateValidationResult(
      isValid: false,
      errorMessage: errorMessage,
    );
  }
}

/// Enhanced coordinate parser with validation
class CoordinateValidator {
  /// Validate and parse coordinate string
  static CoordinateValidationResult validateCoordinates(String input) {
    if (input.trim().isEmpty) {
      return CoordinateValidationResult.invalid('Coordinate string is empty');
    }
    
    final format = CoordinateParser.detectFormat(input);
    if (format == null) {
      return CoordinateValidationResult.invalid('Unrecognized coordinate format');
    }
    
    final coordinates = CoordinateParser.parseCoordinates(input);
    if (coordinates == null) {
      return CoordinateValidationResult.invalid('Invalid coordinate values');
    }
    
    if (!CoordinateParser.isValidCoordinate(
      coordinates.latitude, 
      coordinates.longitude,
    )) {
      return CoordinateValidationResult.invalid(
        'Coordinates out of valid range (lat: -90 to 90, lng: -180 to 180)'
      );
    }
    
    return CoordinateValidationResult.valid(coordinates, format);
  }
  
  /// Get coordinate format examples
  static Map<CoordinateFormat, List<String>> getFormatExamples() {
    return {
      CoordinateFormat.decimalDegrees: [
        '55.7558, 37.6173',
        '55.7558° N, 37.6173° E',
        '-34.6037, -58.3816',
      ],
      CoordinateFormat.degreesMinutesSeconds: [
        '55°45\'21"N, 37°37\'02"E',
        '34°36\'13"S, 58°22\'54"W',
        '40°42\'46"N, 74°00\'22"W',
      ],
      CoordinateFormat.degreesDecimalMinutes: [
        '55°45.35\'N, 37°37.04\'E',
        '34°36.22\'S, 58°22.90\'W',
        '40°42.77\'N, 74°00.37\'W',
      ],
      CoordinateFormat.utm: [
        '37T 414668 6166327',
        '11S 334786 4307748',
        '18T 585628 4507456',
      ],
      CoordinateFormat.mgrs: [
        '37TDJ1466866327',
        '11SLT3478607748',
        '18TXM8562807456',
      ],
    };
  }
  
  /// Get format description
  static String getFormatDescription(CoordinateFormat format) {
    switch (format) {
      case CoordinateFormat.decimalDegrees:
        return 'Decimal Degrees (DD) - Most common format using decimal numbers';
      case CoordinateFormat.degreesMinutesSeconds:
        return 'Degrees, Minutes, Seconds (DMS) - Traditional navigation format';
      case CoordinateFormat.degreesDecimalMinutes:
        return 'Degrees and Decimal Minutes (DDM) - GPS device format';
      case CoordinateFormat.utm:
        return 'Universal Transverse Mercator (UTM) - Grid-based system';
      case CoordinateFormat.mgrs:
        return 'Military Grid Reference System (MGRS) - Military standard';
    }
  }
}