import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'widgets/map_picker_widget.dart';
import 'models/search_suggestion.dart';

void main() => runApp(const MaterialApp(home: LocationPickerPage()));

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng? _selectedLocation;
  SearchSuggestion? _selectedSuggestion;

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
    });
    
    // Show selected location info
    _showLocationInfo(location, suggestion);
  }

  void _showLocationInfo(LatLng location, SearchSuggestion? suggestion) {
    final locationText = suggestion?.displayName ?? 
        '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: $locationText'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор местоположения'),
        actions: [
          if (_selectedLocation != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                // Handle location confirmation
                _confirmLocation();
              },
            ),
        ],
      ),
      body: MapPickerWidget(
        onLocationSelected: _onLocationSelected,
        initialCenter: const LatLng(55.7558, 37.6173), // Moscow
        initialZoom: 12.0,
        showAddressSearch: true,
      ),
      floatingActionButton: _selectedLocation != null
          ? FloatingActionButton.extended(
              onPressed: _confirmLocation,
              label: const Text('Confirm Location'),
              icon: const Icon(Icons.check),
            )
          : null,
    );
  }

  void _confirmLocation() {
    if (_selectedLocation == null) return;
    
    // In a real app, save the location or navigate back with result
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Confirmed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Coordinates: ${_selectedLocation!.latitude.toStringAsFixed(5)}, ${_selectedLocation!.longitude.toStringAsFixed(5)}'),
            if (_selectedSuggestion != null) ...[
              const SizedBox(height: 8),
              Text('Address: ${_selectedSuggestion!.displayName}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
