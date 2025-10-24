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
  bool _isReverseGeocoding = false;

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
      _isReverseGeocoding = false;
    });
    
    // Show selected location info
    _showLocationInfo(location, suggestion);
  }
  
  void _onReverseGeocodingStarted() {
    setState(() {
      _isReverseGeocoding = true;
    });
  }

  void _showLocationInfo(LatLng location, SearchSuggestion? suggestion) {
    String locationText;
    String detailText = '';
    
    if (suggestion != null) {
      locationText = suggestion.displayName;
      if (suggestion.city != null || suggestion.country != null) {
        final parts = <String>[];
        if (suggestion.city != null) parts.add(suggestion.city!);
        if (suggestion.country != null) parts.add(suggestion.country!);
        detailText = parts.join(', ');
      }
    } else {
      locationText = 'Coordinates: ${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected Location:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(locationText),
            if (detailText.isNotEmpty) Text(detailText),
          ],
        ),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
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
      body: Stack(
        children: [
          MapPickerWidget(
            onLocationSelected: _onLocationSelected,
            onReverseGeocodingStarted: _onReverseGeocodingStarted,
            initialCenter: const LatLng(55.7558, 37.6173), // Moscow
            initialZoom: 12.0,
            showAddressSearch: true,
          ),
          if (_isReverseGeocoding)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(width: 16),
                        Text('Getting address...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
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
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Confirmed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_selectedSuggestion != null) ...[
              const Text(
                'Address:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(_selectedSuggestion!.displayName),
              const SizedBox(height: 12),
              if (_selectedSuggestion!.city != null) ...[
                Text('City: ${_selectedSuggestion!.city}'),
                const SizedBox(height: 4),
              ],
              if (_selectedSuggestion!.country != null) ...[
                Text('Country: ${_selectedSuggestion!.country}'),
                const SizedBox(height: 8),
              ],
            ],
            const Text(
              'Coordinates:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Here you would save the location in a real app
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Location saved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
