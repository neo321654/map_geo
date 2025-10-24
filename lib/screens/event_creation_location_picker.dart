import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/map_picker_widget.dart';
import '../models/search_suggestion.dart';
import '../services/event_creation_service.dart';

/// Location picker screen for Events → Create Event functionality
class EventCreationLocationPicker extends StatefulWidget {
  /// Initial event data if editing
  final EventCreationData? initialEventData;
  
  /// Callback when location is selected
  final Function(EventLocationData)? onLocationSelected;
  
  /// Whether location is required for event creation
  final bool isRequired;
  
  /// Custom validation for location
  final String? Function(LatLng?)? locationValidator;

  const EventCreationLocationPicker({
    super.key,
    this.initialEventData,
    this.onLocationSelected,
    this.isRequired = true,
    this.locationValidator,
  });

  @override
  State<EventCreationLocationPicker> createState() => _EventCreationLocationPickerState();
}

class _EventCreationLocationPickerState extends State<EventCreationLocationPicker> {
  final EventCreationService _eventService = EventCreationService();
  final TextEditingController _venueNameController = TextEditingController();
  final TextEditingController _venueDescriptionController = TextEditingController();
  
  LatLng? _selectedLocation;
  SearchSuggestion? _selectedSuggestion;
  bool _isLoading = false;
  bool _isIndoorEvent = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _initializeFromEventData();
  }

  @override
  void dispose() {
    _venueNameController.dispose();
    _venueDescriptionController.dispose();
    super.dispose();
  }

  void _initializeFromEventData() {
    if (widget.initialEventData?.location != null) {
      final locationData = widget.initialEventData!.location!;
      _selectedLocation = locationData.coordinates;
      _venueNameController.text = locationData.venueName ?? '';
      _venueDescriptionController.text = locationData.venueDescription ?? '';
      _isIndoorEvent = locationData.isIndoorEvent;
    }
  }

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
      _validationError = null;
      
      // Auto-fill venue name if we have a suggestion
      if (suggestion != null && _venueNameController.text.isEmpty) {
        _venueNameController.text = suggestion.displayName;
      }
    });
  }

  bool _validateLocation() {
    if (widget.isRequired && _selectedLocation == null) {
      setState(() {
        _validationError = 'Please select a location for the event';
      });
      return false;
    }

    if (widget.locationValidator != null) {
      final error = widget.locationValidator!(_selectedLocation);
      if (error != null) {
        setState(() {
          _validationError = error;
        });
        return false;
      }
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
      final locationData = EventLocationData(
        coordinates: _selectedLocation!,
        address: _selectedSuggestion?.displayName,
        city: _selectedSuggestion?.city,
        country: _selectedSuggestion?.country,
        venueName: _venueNameController.text.trim().isNotEmpty 
            ? _venueNameController.text.trim() 
            : null,
        venueDescription: _venueDescriptionController.text.trim().isNotEmpty 
            ? _venueDescriptionController.text.trim() 
            : null,
        isIndoorEvent: _isIndoorEvent,
      );

      // Validate location with service
      await _eventService.validateEventLocation(locationData);

      // Call callback if provided
      widget.onLocationSelected?.call(locationData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event location set successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back with result
        Navigator.of(context).pop(locationData);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _validationError = e.toString();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location validation failed: ${e.toString()}'),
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

  Widget _buildLocationDetailsForm() {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Venue Details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _venueNameController,
              decoration: const InputDecoration(
                labelText: 'Venue Name',
                hintText: 'e.g., Conference Center, Park, etc.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _venueDescriptionController,
              decoration: const InputDecoration(
                labelText: 'Venue Description (Optional)',
                hintText: 'Additional details about the venue',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Indoor Event'),
              subtitle: const Text('Check if this is an indoor event'),
              value: _isIndoorEvent,
              onChanged: (value) {
                setState(() {
                  _isIndoorEvent = value ?? false;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Event Location'),
        actions: [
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
                  child: _buildLocationDetailsForm(),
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
                  : const Text('Confirm Event Location'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simplified event creation location picker
class SimpleEventCreationLocationPicker extends StatelessWidget {
  final Function(EventLocationData)? onLocationSelected;
  final bool isRequired;

  const SimpleEventCreationLocationPicker({
    super.key,
    this.onLocationSelected,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return EventCreationLocationPicker(
      onLocationSelected: onLocationSelected,
      isRequired: isRequired,
    );
  }
}

/// Widget for displaying event location in creation form
class EventLocationFormField extends StatefulWidget {
  final EventLocationData? initialLocation;
  final Function(EventLocationData?)? onLocationChanged;
  final bool isRequired;
  final String? Function(EventLocationData?)? validator;

  const EventLocationFormField({
    super.key,
    this.initialLocation,
    this.onLocationChanged,
    this.isRequired = true,
    this.validator,
  });

  @override
  State<EventLocationFormField> createState() => _EventLocationFormFieldState();
}

class _EventLocationFormFieldState extends State<EventLocationFormField> {
  EventLocationData? _currentLocation;

  @override
  void initState() {
    super.initState();
    _currentLocation = widget.initialLocation;
  }

  Future<void> _selectLocation() async {
    final result = await Navigator.of(context).push<EventLocationData>(
      MaterialPageRoute(
        builder: (context) => EventCreationLocationPicker(
          initialEventData: _currentLocation != null 
              ? EventCreationData(location: _currentLocation)
              : null,
          isRequired: widget.isRequired,
          locationValidator: widget.validator != null
              ? (location) => widget.validator!(
                  location != null 
                      ? EventLocationData(coordinates: location)
                      : null
                )
              : null,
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
                  'Event Location${widget.isRequired ? ' *' : ''}',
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
              if (_currentLocation!.venueName != null) ...[
                Text(
                  _currentLocation!.venueName!,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
              ],
              if (_currentLocation!.address != null) ...[
                Text(
                  _currentLocation!.address!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                'Coordinates: ${_currentLocation!.coordinates.latitude.toStringAsFixed(5)}, ${_currentLocation!.coordinates.longitude.toStringAsFixed(5)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_currentLocation!.isIndoorEvent) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.home, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Indoor Event',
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
}