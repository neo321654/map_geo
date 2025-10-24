import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/map_picker_widget.dart';
import '../models/search_suggestion.dart';
import '../services/registration_service.dart';

/// Location picker screen for Registration → Location Selection functionality
class RegistrationLocationPicker extends StatefulWidget {
  /// Initial registration data if continuing registration
  final RegistrationData? initialData;
  
  /// Callback when location is selected
  final Function(UserRegistrationLocation)? onLocationSelected;
  
  /// Whether location is required for registration
  final bool isRequired;
  
  /// Registration step (for multi-step registration)
  final int? currentStep;
  
  /// Total registration steps
  final int? totalSteps;

  const RegistrationLocationPicker({
    super.key,
    this.initialData,
    this.onLocationSelected,
    this.isRequired = true,
    this.currentStep,
    this.totalSteps,
  });

  @override
  State<RegistrationLocationPicker> createState() => _RegistrationLocationPickerState();
}

class _RegistrationLocationPickerState extends State<RegistrationLocationPicker> {
  final RegistrationService _registrationService = RegistrationService();
  
  LatLng? _selectedLocation;
  SearchSuggestion? _selectedSuggestion;
  LocationPrivacyLevel _privacyLevel = LocationPrivacyLevel.city;
  bool _allowLocationSharing = true;
  bool _setAsHomeLocation = false;
  bool _isLoading = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _initializeFromRegistrationData();
  }

  void _initializeFromRegistrationData() {
    if (widget.initialData?.location != null) {
      final locationData = widget.initialData!.location!;
      _selectedLocation = locationData.coordinates;
      _privacyLevel = locationData.privacyLevel;
      _allowLocationSharing = locationData.allowSharing;
      _setAsHomeLocation = locationData.isHomeLocation;
    }
  }

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
      _validationError = null;
    });
  }

  bool _validateLocation() {
    if (widget.isRequired && _selectedLocation == null) {
      setState(() {
        _validationError = 'Please select your location to continue registration';
      });
      return false;
    }

    setState(() {
      _validationError = null;
    });
    return true;
  }

  Future<void> _confirmLocation() async {
    if (!_validateLocation()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final locationData = UserRegistrationLocation(
        coordinates: _selectedLocation!,
        address: _selectedSuggestion?.displayName,
        city: _selectedSuggestion?.city,
        country: _selectedSuggestion?.country,
        privacyLevel: _privacyLevel,
        allowSharing: _allowLocationSharing,
        isHomeLocation: _setAsHomeLocation,
      );

      // Validate location with registration service
      await _registrationService.validateRegistrationLocation(locationData);

      // Save to registration data
      await _registrationService.saveRegistrationLocation(locationData);

      // Call callback if provided
      widget.onLocationSelected?.call(locationData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location saved successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back or to next step
        Navigator.of(context).pop(locationData);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _validationError = e.toString();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save location: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentLocation = await _registrationService.getCurrentLocation();
      if (currentLocation != null && mounted) {
        setState(() {
          _selectedLocation = currentLocation;
          _selectedSuggestion = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get current location: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildPrivacySettings() {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Location Privacy Level',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            ...LocationPrivacyLevel.values.map((level) {
              return RadioListTile<LocationPrivacyLevel>(
                title: Text(_getPrivacyLevelTitle(level)),
                subtitle: Text(_getPrivacyLevelDescription(level)),
                value: level,
                groupValue: _privacyLevel,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _privacyLevel = value;
                    });
                  }
                },
              );
            }),
            const Divider(),
            SwitchListTile(
              title: const Text('Allow location sharing'),
              subtitle: const Text('Let others see your general location'),
              value: _allowLocationSharing,
              onChanged: (value) {
                setState(() {
                  _allowLocationSharing = value;
                });
              },
            ),
            SwitchListTile(
              title: const Text('Set as home location'),
              subtitle: const Text('Use this as your default location'),
              value: _setAsHomeLocation,
              onChanged: (value) {
                setState(() {
                  _setAsHomeLocation = value;
                });
              },
            ),
            if (_validationError != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _validationError!,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getPrivacyLevelTitle(LocationPrivacyLevel level) {
    switch (level) {
      case LocationPrivacyLevel.exact:
        return 'Exact Location';
      case LocationPrivacyLevel.city:
        return 'City Only';
      case LocationPrivacyLevel.region:
        return 'Region Only';
      case LocationPrivacyLevel.country:
        return 'Country Only';
      case LocationPrivacyLevel.hidden:
        return 'Hidden';
    }
  }

  String _getPrivacyLevelDescription(LocationPrivacyLevel level) {
    switch (level) {
      case LocationPrivacyLevel.exact:
        return 'Show your exact location to other users';
      case LocationPrivacyLevel.city:
        return 'Show only your city to other users';
      case LocationPrivacyLevel.region:
        return 'Show only your region/state to other users';
      case LocationPrivacyLevel.country:
        return 'Show only your country to other users';
      case LocationPrivacyLevel.hidden:
        return 'Don\'t show your location to other users';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set Your Location'),
            if (widget.currentStep != null && widget.totalSteps != null)
              Text(
                'Step ${widget.currentStep} of ${widget.totalSteps}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _isLoading ? null : _getCurrentLocation,
            tooltip: 'Use current location',
          ),
          if (!widget.isRequired)
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Skip'),
            ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                flex: 2,
                child: MapPickerWidget(
                  onLocationSelected: _onLocationSelected,
                  initialCenter: _selectedLocation ?? 
                      const LatLng(55.7558, 37.6173), // Moscow default
                  initialZoom: 12.0,
                  showAddressSearch: true,
                ),
              ),
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  child: _buildPrivacySettings(),
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_selectedLocation != null) ...[
              Text(
                'Selected Location:',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              if (_selectedSuggestion != null) ...[
                Text(
                  _selectedSuggestion!.displayName,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ] else ...[
                Text(
                  'Coordinates: ${_selectedLocation!.latitude.toStringAsFixed(5)}, ${_selectedLocation!.longitude.toStringAsFixed(5)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 4),
              Text(
                'Privacy: ${_getPrivacyLevelTitle(_privacyLevel)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
            ],
            ElevatedButton(
              onPressed: (_selectedLocation != null && !_isLoading) 
                  ? _confirmLocation 
                  : null,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      widget.currentStep != null && widget.currentStep! < (widget.totalSteps ?? 1)
                          ? 'Continue Registration'
                          : 'Complete Registration'
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simplified registration location picker
class SimpleRegistrationLocationPicker extends StatelessWidget {
  final Function(UserRegistrationLocation)? onLocationSelected;
  final bool isRequired;

  const SimpleRegistrationLocationPicker({
    super.key,
    this.onLocationSelected,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return RegistrationLocationPicker(
      onLocationSelected: onLocationSelected,
      isRequired: isRequired,
    );
  }
}

/// Widget for displaying location step in registration form
class RegistrationLocationStep extends StatefulWidget {
  final UserRegistrationLocation? initialLocation;
  final Function(UserRegistrationLocation?)? onLocationChanged;
  final bool isRequired;

  const RegistrationLocationStep({
    super.key,
    this.initialLocation,
    this.onLocationChanged,
    this.isRequired = true,
  });

  @override
  State<RegistrationLocationStep> createState() => _RegistrationLocationStepState();
}

class _RegistrationLocationStepState extends State<RegistrationLocationStep> {
  UserRegistrationLocation? _currentLocation;

  @override
  void initState() {
    super.initState();
    _currentLocation = widget.initialLocation;
  }

  Future<void> _selectLocation() async {
    final result = await Navigator.of(context).push<UserRegistrationLocation>(
      MaterialPageRoute(
        builder: (context) => RegistrationLocationPicker(
          initialData: _currentLocation != null 
              ? RegistrationData(location: _currentLocation)
              : null,
          isRequired: widget.isRequired,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _currentLocation = result;
      });
      widget.onLocationChanged?.call(result);
    }
  }

  void _clearLocation() {
    setState(() {
      _currentLocation = null;
    });
    widget.onLocationChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Location${widget.isRequired ? ' *' : ''}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_currentLocation != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearLocation,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_currentLocation != null) ...[
              if (_currentLocation!.address != null) ...[
                Text(
                  _currentLocation!.address!,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                'Privacy: ${_getPrivacyLevelTitle(_currentLocation!.privacyLevel)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Coordinates: ${_currentLocation!.coordinates.latitude.toStringAsFixed(5)}, ${_currentLocation!.coordinates.longitude.toStringAsFixed(5)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_currentLocation!.isHomeLocation) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.home, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Set as home location',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _selectLocation,
                child: const Text('Change Location'),
              ),
            ] else ...[
              const Text('No location selected'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _selectLocation,
                child: const Text('Select Location'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getPrivacyLevelTitle(LocationPrivacyLevel level) {
    switch (level) {
      case LocationPrivacyLevel.exact:
        return 'Exact Location';
      case LocationPrivacyLevel.city:
        return 'City Only';
      case LocationPrivacyLevel.region:
        return 'Region Only';
      case LocationPrivacyLevel.country:
        return 'Country Only';
      case LocationPrivacyLevel.hidden:
        return 'Hidden';
    }
  }
}