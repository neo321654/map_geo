import 'package:latlong2/latlong.dart';

/// Service for managing user registration and location data
class RegistrationService {
  // In a real app, this would use SharedPreferences, SQLite, or a backend API
  static RegistrationData? _currentRegistration;
  
  /// Save registration location data
  Future<void> saveRegistrationLocation(UserRegistrationLocation location) async {
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 500));
    
    _currentRegistration = (_currentRegistration ?? RegistrationData()).copyWith(
      location: location,
    );
  }
  
  /// Get current registration data
  Future<RegistrationData?> getRegistrationData() async {
    // Simulate async storage operation
    await Future.delayed(const Duration(milliseconds: 200));
    
    return _currentRegistration;
  }
  
  /// Validate registration location
  Future<void> validateRegistrationLocation(UserRegistrationLocation location) async {
    // Simulate async validation
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Basic validation
    if (!_isValidCoordinate(location.coordinates)) {
      throw RegistrationException('Invalid coordinates provided');
    }
    
    // Check if location is in a supported region
    if (!_isSupportedRegion(location.coordinates)) {
      throw RegistrationException('Service is not available in this region');
    }
    
    // Validate privacy settings
    if (location.allowSharing && location.privacyLevel == LocationPrivacyLevel.hidden) {
      throw RegistrationException('Cannot share location when privacy is set to hidden');
    }
  }
  
  /// Get current device location
  Future<LatLng?> getCurrentLocation() async {
    // Simulate getting current location
    // In a real app, use geolocator package or similar
    await Future.delayed(const Duration(seconds: 2));
    
    // Return mock current location (Moscow)
    return const LatLng(55.7558, 37.6173);
  }
  
  /// Complete user registration
  Future<String> completeRegistration(RegistrationData registrationData) async {
    // Validate all registration data
    await _validateCompleteRegistration(registrationData);
    
    // Simulate registration completion
    await Future.delayed(const Duration(seconds: 2));
    
    // Clear temporary registration data
    _currentRegistration = null;
    
    // Return mock user ID
    return 'user_${DateTime.now().millisecondsSinceEpoch}';
  }
  
  /// Get location suggestions based on user input
  Future<List<LocationSuggestion>> getLocationSuggestions(String query) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 600));
    
    // Return mock suggestions
    return [
      LocationSuggestion(
        name: 'Moscow, Russia',
        coordinates: const LatLng(55.7558, 37.6173),
        type: LocationType.city,
        population: 12500000,
      ),
      LocationSuggestion(
        name: 'St. Petersburg, Russia',
        coordinates: const LatLng(59.9311, 30.3609),
        type: LocationType.city,
        population: 5400000,
      ),
      LocationSuggestion(
        name: 'Novosibirsk, Russia',
        coordinates: const LatLng(55.0084, 82.9357),
        type: LocationType.city,
        population: 1600000,
      ),
    ];
  }
  
  /// Get privacy recommendations based on location
  Future<List<PrivacyRecommendation>> getPrivacyRecommendations(
    LatLng location,
  ) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      const PrivacyRecommendation(
        level: LocationPrivacyLevel.city,
        reason: 'Recommended for most users - shows your city without exact location',
        benefits: ['Connect with local users', 'Maintain reasonable privacy'],
        risks: ['City-level location visible to other users'],
      ),
      const PrivacyRecommendation(
        level: LocationPrivacyLevel.region,
        reason: 'Good balance of privacy and functionality',
        benefits: ['Regional connections', 'Enhanced privacy'],
        risks: ['Fewer local connections'],
      ),
    ];
  }
  
  /// Update registration step
  Future<void> updateRegistrationStep(int step, Map<String, dynamic> data) async {
    // Simulate async operation
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Update registration data based on step
    _currentRegistration = (_currentRegistration ?? RegistrationData()).copyWith(
      currentStep: step,
    );
  }
  
  /// Check if email/username is available
  Future<bool> checkAvailability(String value, {bool isEmail = true}) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Mock availability check
    return !value.toLowerCase().contains('taken');
  }
  
  /// Send verification code to location (for location verification)
  Future<void> sendLocationVerification(LatLng location) async {
    // Simulate sending verification
    await Future.delayed(const Duration(seconds: 1));
    
    // In a real app, this might send SMS to nearby businesses or use other verification methods
  }
  
  /// Verify location code
  Future<bool> verifyLocationCode(String code) async {
    // Simulate verification
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock verification (accept "1234" as valid code)
    return code == "1234";
  }
  
  // Helper methods
  
  bool _isValidCoordinate(LatLng coordinates) {
    return coordinates.latitude >= -90 && 
           coordinates.latitude <= 90 &&
           coordinates.longitude >= -180 && 
           coordinates.longitude <= 180;
  }
  
  bool _isSupportedRegion(LatLng coordinates) {
    // Mock supported regions check
    // In a real app, this would check against supported countries/regions
    return true;
  }
  
  Future<void> _validateCompleteRegistration(RegistrationData data) async {
    if (data.location == null) {
      throw RegistrationException('Location is required for registration');
    }
    
    // Add other validation as needed
  }
}

/// User registration location data
class UserRegistrationLocation {
  final LatLng coordinates;
  final String? address;
  final String? city;
  final String? country;
  final LocationPrivacyLevel privacyLevel;
  final bool allowSharing;
  final bool isHomeLocation;
  final DateTime? timestamp;
  
  const UserRegistrationLocation({
    required this.coordinates,
    this.address,
    this.city,
    this.country,
    this.privacyLevel = LocationPrivacyLevel.city,
    this.allowSharing = true,
    this.isHomeLocation = false,
    this.timestamp,
  });
  
  /// Create a copy with updated fields
  UserRegistrationLocation copyWith({
    LatLng? coordinates,
    String? address,
    String? city,
    String? country,
    LocationPrivacyLevel? privacyLevel,
    bool? allowSharing,
    bool? isHomeLocation,
    DateTime? timestamp,
  }) {
    return UserRegistrationLocation(
      coordinates: coordinates ?? this.coordinates,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      privacyLevel: privacyLevel ?? this.privacyLevel,
      allowSharing: allowSharing ?? this.allowSharing,
      isHomeLocation: isHomeLocation ?? this.isHomeLocation,
      timestamp: timestamp ?? this.timestamp,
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
      'privacyLevel': privacyLevel.name,
      'allowSharing': allowSharing,
      'isHomeLocation': isHomeLocation,
      'timestamp': timestamp?.millisecondsSinceEpoch,
    };
  }
  
  /// Create from JSON
  factory UserRegistrationLocation.fromJson(Map<String, dynamic> json) {
    return UserRegistrationLocation(
      coordinates: LatLng(
        json['latitude'] as double,
        json['longitude'] as double,
      ),
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      privacyLevel: LocationPrivacyLevel.values.firstWhere(
        (e) => e.name == json['privacyLevel'],
        orElse: () => LocationPrivacyLevel.city,
      ),
      allowSharing: json['allowSharing'] as bool? ?? true,
      isHomeLocation: json['isHomeLocation'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int)
          : null,
    );
  }
}

/// Registration data model
class RegistrationData {
  final String? email;
  final String? username;
  final String? firstName;
  final String? lastName;
  final UserRegistrationLocation? location;
  final int? currentStep;
  final DateTime? startedAt;
  
  const RegistrationData({
    this.email,
    this.username,
    this.firstName,
    this.lastName,
    this.location,
    this.currentStep,
    this.startedAt,
  });
  
  /// Create a copy with updated fields
  RegistrationData copyWith({
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    UserRegistrationLocation? location,
    int? currentStep,
    DateTime? startedAt,
  }) {
    return RegistrationData(
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      location: location ?? this.location,
      currentStep: currentStep ?? this.currentStep,
      startedAt: startedAt ?? this.startedAt,
    );
  }
}

/// Location privacy levels
enum LocationPrivacyLevel {
  exact,    // Show exact coordinates
  city,     // Show city only
  region,   // Show region/state only
  country,  // Show country only
  hidden,   // Don't show location
}

/// Location suggestion for registration
class LocationSuggestion {
  final String name;
  final LatLng coordinates;
  final LocationType type;
  final int? population;
  final String? timezone;
  
  const LocationSuggestion({
    required this.name,
    required this.coordinates,
    required this.type,
    this.population,
    this.timezone,
  });
}

/// Location types for suggestions
enum LocationType {
  country,
  region,
  city,
  district,
  neighborhood,
}

/// Privacy recommendation
class PrivacyRecommendation {
  final LocationPrivacyLevel level;
  final String reason;
  final List<String> benefits;
  final List<String> risks;
  
  const PrivacyRecommendation({
    required this.level,
    required this.reason,
    required this.benefits,
    required this.risks,
  });
}

/// Registration exception
class RegistrationException implements Exception {
  final String message;
  
  const RegistrationException(this.message);
  
  @override
  String toString() => 'RegistrationException: $message';
}