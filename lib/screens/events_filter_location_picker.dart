import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/map_picker_widget.dart';
import '../models/search_suggestion.dart';
import '../services/event_filter_service.dart';

/// Location picker screen for Events → Filter functionality
class EventsFilterLocationPicker extends StatefulWidget {
  /// Current filter configuration
  final EventLocationFilter? currentFilter;
  
  /// Callback when filter is applied
  final Function(EventLocationFilter)? onFilterApplied;
  
  /// Whether to show radius selection
  final bool showRadiusSelection;

  const EventsFilterLocationPicker({
    super.key,
    this.currentFilter,
    this.onFilterApplied,
    this.showRadiusSelection = true,
  });

  @override
  State<EventsFilterLocationPicker> createState() => _EventsFilterLocationPickerState();
}

class _EventsFilterLocationPickerState extends State<EventsFilterLocationPicker> {
  final EventFilterService _filterService = EventFilterService();
  
  LatLng? _selectedLocation;
  SearchSuggestion? _selectedSuggestion;
  double _selectedRadius = 5.0; // km
  bool _isLoading = false;
  
  // Predefined radius options
  final List<double> _radiusOptions = [1.0, 2.0, 5.0, 10.0, 20.0, 50.0];

  @override
  void initState() {
    super.initState();
    _initializeFromCurrentFilter();
  }

  void _initializeFromCurrentFilter() {
    if (widget.currentFilter != null) {
      _selectedLocation = widget.currentFilter!.center;
      _selectedRadius = widget.currentFilter!.radiusKm;
      // Note: We don't have the original suggestion, so it will be null
    }
  }

  void _onLocationSelected(LatLng location, SearchSuggestion? suggestion) {
    setState(() {
      _selectedLocation = location;
      _selectedSuggestion = suggestion;
    });
  }

  Future<void> _applyFilter() async {
    if (_selectedLocation == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final filter = EventLocationFilter(
        center: _selectedLocation!,
        radiusKm: _selectedRadius,
        address: _selectedSuggestion?.displayName,
        city: _selectedSuggestion?.city,
        country: _selectedSuggestion?.country,
      );

      // Save filter to service
      await _filterService.saveLocationFilter(filter);

      // Call callback if provided
      widget.onFilterApplied?.call(filter);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location filter applied successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back with result
        Navigator.of(context).pop(filter);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to apply filter: ${e.toString()}'),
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

  Future<void> _clearFilter() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _filterService.clearLocationFilter();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location filter cleared'),
            backgroundColor: Colors.orange,
          ),
        );

        // Navigate back with null result to indicate cleared filter
        Navigator.of(context).pop(null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to clear filter: ${e.toString()}'),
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

  Widget _buildRadiusSelector() {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Radius',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8.0,
              children: _radiusOptions.map((radius) {
                final isSelected = _selectedRadius == radius;
                return FilterChip(
                  label: Text('${radius.toInt()} km'),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedRadius = radius;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              'Custom radius: ${_selectedRadius.toStringAsFixed(1)} km',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Slider(
              value: _selectedRadius,
              min: 0.5,
              max: 100.0,
              divisions: 199,
              label: '${_selectedRadius.toStringAsFixed(1)} km',
              onChanged: (value) {
                setState(() {
                  _selectedRadius = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Events by Location'),
        actions: [
          if (widget.currentFilter != null)
            TextButton(
              onPressed: _isLoading ? null : _clearFilter,
              child: const Text('Clear'),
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
              if (widget.showRadiusSelection)
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    child: _buildRadiusSelector(),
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
                  Text(
                    'Filter Configuration:',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_selectedSuggestion != null) ...[
                    Text(
                      'Location: ${_selectedSuggestion!.displayName}',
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
                  if (widget.showRadiusSelection) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Radius: ${_selectedRadius.toStringAsFixed(1)} km',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _applyFilter,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Apply Location Filter'),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

/// Simplified events filter location picker
class SimpleEventsFilterLocationPicker extends StatelessWidget {
  final Function(EventLocationFilter?)? onFilterChanged;
  final EventLocationFilter? currentFilter;

  const SimpleEventsFilterLocationPicker({
    super.key,
    this.onFilterChanged,
    this.currentFilter,
  });

  @override
  Widget build(BuildContext context) {
    return EventsFilterLocationPicker(
      currentFilter: currentFilter,
      onFilterApplied: onFilterChanged,
    );
  }
}

/// Widget for displaying current location filter
class LocationFilterDisplay extends StatefulWidget {
  final VoidCallback? onEditPressed;
  final VoidCallback? onClearPressed;

  const LocationFilterDisplay({
    super.key,
    this.onEditPressed,
    this.onClearPressed,
  });

  @override
  State<LocationFilterDisplay> createState() => _LocationFilterDisplayState();
}

class _LocationFilterDisplayState extends State<LocationFilterDisplay> {
  final EventFilterService _filterService = EventFilterService();
  EventLocationFilter? _currentFilter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentFilter();
  }

  Future<void> _loadCurrentFilter() async {
    try {
      final filter = await _filterService.getLocationFilter();
      if (mounted) {
        setState(() {
          _currentFilter = filter;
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
              Text('Loading filter...'),
            ],
          ),
        ),
      );
    }

    if (_currentFilter == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location Filter',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text('No location filter applied'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: widget.onEditPressed,
                child: const Text('Set Location Filter'),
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
                  'Location Filter',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: widget.onEditPressed,
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: widget.onClearPressed,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_currentFilter!.address != null) ...[
              Text(
                _currentFilter!.address!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
            ],
            Text(
              'Radius: ${_currentFilter!.radiusKm.toStringAsFixed(1)} km',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Center: ${_currentFilter!.center.latitude.toStringAsFixed(5)}, ${_currentFilter!.center.longitude.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}