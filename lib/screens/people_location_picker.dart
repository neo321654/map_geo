import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/map_picker_widget.dart';
import '../models/search_suggestion.dart';
import '../services/user_location_service.dart';

/// Location picker screen for People → Set Point functionality
class PeopleLocationPicker extends StatefulWidget {
  /// Initial user location if available
  final LatLng? initialLocation;
  
  /// Callback when location is confirmed
  final Function(LatLng, SearchSuggestion?)? onLocationConfirmed;
  
  /// Whether this is for setting user's home location
  final bool isHomeLocation;

  const PeopleLocationPicker({
    super.key,
    this.initialLocation,
    this.onLocationConfirmed,
    this.isHomeLocation = false,
  });

  @override
  State<PeopleLocationPicker> createState() => _PeopleLocationPickerState();
}

class _PeopleLocationPickerState extends State<PeopleLocationPicker> {
  final UserLocationService _userLocationService = UserLocationService();
  
  LatLng? _selectedLocation;
  SearchSuggestion? _selectedSuggestion;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
  }

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
    });
  }

  Future<void> _confirmLocation() async {
    if (_selectedLocation == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Save location to user settings
      await _userLocationService.saveUserLocation(
        _selectedLocation!,
        suggestion: _selectedSuggestion,
        isHomeLocation: widget.isHomeLocation,
      );

      // Call callback if provided
      widget.onLocationConfirmed?.call(_selectedLocation!, _selectedSuggestion);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isHomeLocation 
                  ? 'Home location saved successfully'
                  : 'Location saved successfully'
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back
        Navigator.of(context).pop(_selectedLocation);
      }
    } catch (e) {
      if (mounted) {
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

  void _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentLocation = await _userLocationService.getCurrentLocation();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isHomeLocation 
              ? 'Set Home Location' 
              : 'Set Your Location'
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _isLoading ? null : _getCurrentLocation,
            tooltip: 'Use current location',
          ),
        ],
      ),
      body: Stack(
        children: [
          MapPickerWidget(
            onLocationSelected: _onLocationSelected,
            initialCenter: widget.initialLocation ?? 
                const LatLng(55.7558, 37.6173), // Moscow default
            initialZoom: 12.0,
            showAddressSearch: true,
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
      bottomNavigationBar: _selectedLocation != null
          ? Container(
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
                  if (_selectedSuggestion != null) ...[
                    Text(
                      'Selected Location:',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedSuggestion!.displayName,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    'Coordinates: ${_selectedLocation!.latitude.toStringAsFixed(5)}, ${_selectedLocation!.longitude.toStringAsFixed(5)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _confirmLocation,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            widget.isHomeLocation 
                                ? 'Set as Home Location'
                                : 'Confirm Location'
                          ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

/// Simplified people location picker for quick integration
class SimplePeopleLocationPicker extends StatelessWidget {
  final Function(LatLng)? onLocationSelected;
  final bool isHomeLocation;

  const SimplePeopleLocationPicker({
    super.key,
    this.onLocationSelected,
    this.isHomeLocation = false,
  });

  @override
  Widget build(BuildContext context) {
    return PeopleLocationPicker(
      isHomeLocation: isHomeLocation,
      onLocationConfirmed: onLocationSelected != null
          ? (location, suggestion) => onLocationSelected!(location)
          : null,
    );
  }
}

/// Widget for displaying user's current location setting
class UserLocationDisplay extends StatefulWidget {
  final bool isHomeLocation;
  final VoidCallback? onEditPressed;

  const UserLocationDisplay({
    super.key,
    this.isHomeLocation = false,
    this.onEditPressed,
  });

  @override
  State<UserLocationDisplay> createState() => _UserLocationDisplayState();
}

class _UserLocationDisplayState extends State<UserLocationDisplay> {
  final UserLocationService _userLocationService = UserLocationService();
  UserLocationData? _locationData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  Future<void> _loadUserLocation() async {
    try {
      final locationData = await _userLocationService.getUserLocation(
        isHomeLocation: widget.isHomeLocation,
      );
      if (mounted) {
        setState(() {
          _locationData = locationData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Loading location...'),
            ],
          ),
        ),
      );
    }

    if (_locationData == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isHomeLocation ? 'Home Location' : 'Your Location',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text('No location set'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: widget.onEditPressed,
                child: const Text('Set Location'),
              ),
            ],
          ),
        ),
      );
    }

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
                  widget.isHomeLocation ? 'Home Location' : 'Your Location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: widget.onEditPressed,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_locationData!.address != null) ...[
              Text(
                _locationData!.address!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
            ],
            Text(
              'Coordinates: ${_locationData!.coordinates.latitude.toStringAsFixed(5)}, ${_locationData!.coordinates.longitude.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_locationData!.lastUpdated != null) ...[
              const SizedBox(height: 4),
              Text(
                'Updated: ${_formatDate(_locationData!.lastUpdated!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}