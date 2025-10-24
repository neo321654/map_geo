import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../managers/location_search_manager.dart';
import 'address_search_widget.dart';

/// Enhanced map picker widget with integrated address search
class MapPickerWidget extends StatefulWidget {
  /// Callback when a location is selected
  final Function(LatLng, SearchSuggestion?) onLocationSelected;
  
  /// Callback when reverse geocoding starts
  final VoidCallback? onReverseGeocodingStarted;
  
  /// Initial center position for the map
  final LatLng initialCenter;
  
  /// Initial zoom level
  final double initialZoom;
  
  /// Location search manager
  final LocationSearchManager? searchManager;
  
  /// Whether to show the address search field
  final bool showAddressSearch;
  
  /// Whether to show zoom control buttons
  final bool showZoomControls;
  
  /// Custom marker widget
  final Widget? markerWidget;
  
  /// Map controller for external control
  final MapController? mapController;
  
  /// Custom tile layer URL template
  final String? tileUrlTemplate;
  
  /// Custom tile layer subdomains
  final List<String>? tileSubdomains;
  
  /// User agent for tile requests
  final String? userAgent;
  
  /// Whether map interaction is enabled
  final bool interactive;
  
  /// Minimum zoom level
  final double minZoom;
  
  /// Maximum zoom level
  final double maxZoom;
  
  /// Custom map options
  final MapOptions? customMapOptions;

  const MapPickerWidget({
    super.key,
    required this.onLocationSelected,
    this.onReverseGeocodingStarted,
    this.initialCenter = const LatLng(55.7558, 37.6173), // Moscow
    this.initialZoom = 12.0,
    this.searchManager,
    this.showAddressSearch = true,
    this.showZoomControls = true,
    this.markerWidget,
    this.mapController,
    this.tileUrlTemplate,
    this.tileSubdomains,
    this.userAgent,
    this.interactive = true,
    this.minZoom = 1.0,
    this.maxZoom = 18.0,
    this.customMapOptions,
  });

  @override
  State<MapPickerWidget> createState() => _MapPickerWidgetState();
}

class _MapPickerWidgetState extends State<MapPickerWidget>
    with TickerProviderStateMixin {
  late MapController _mapController;
  late LocationSearchManager _searchManager;
  
  late LatLng _currentCenter;
  Marker? _currentMarker;
  late AnimationController _markerAnimationController;
  late Animation<double> _markerScaleAnimation;

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialCenter;
    _mapController = widget.mapController ?? MapController();
    _searchManager = widget.searchManager ?? 
        LocationSearchManagerFactory.create();
    
    // Set up marker animation
    _markerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _markerScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _markerAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _markerAnimationController.dispose();
    super.dispose();
  }

  void _onMapTap(TapPosition tapPosition, LatLng position) async {
    if (!widget.interactive) return;
    
    _setMarkerPosition(position);
    
    // Notify that reverse geocoding is starting
    widget.onReverseGeocodingStarted?.call();
    
    // Perform reverse geocoding to get address
    try {
      final suggestion = await _searchManager.reverseGeocode(position);
      widget.onLocationSelected(position, suggestion);
    } catch (e) {
      // If reverse geocoding fails, just use coordinates
      widget.onLocationSelected(position, null);
    }
  }

  void _onAddressSelected(LatLng position, SearchSuggestion? suggestion) {
    _setMarkerPosition(position);
    _moveMapToPosition(position);
    widget.onLocationSelected(position, suggestion);
  }

  void _setMarkerPosition(LatLng position) {
    setState(() {
      _currentCenter = position;
      _currentMarker = Marker(
        point: position,
        width: 40,
        height: 40,
        child: AnimatedBuilder(
          animation: _markerScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _markerScaleAnimation.value,
              child: widget.markerWidget ?? _buildDefaultMarker(),
            );
          },
        ),
      );
    });
    
    // Animate marker appearance
    _markerAnimationController.reset();
    _markerAnimationController.forward();
  }

  void _moveMapToPosition(LatLng position, {double? zoom}) {
    final targetZoom = zoom ?? _calculateOptimalZoom(position);
    _mapController.move(position, targetZoom);
  }

  double _calculateOptimalZoom(LatLng position) {
    // For address searches, use a higher zoom level
    // For coordinate inputs, maintain current zoom or use default
    return 15.0;
  }

  void _zoomIn() {
    final currentZoom = _mapController.camera.zoom;
    final newZoom = (currentZoom + 1).clamp(widget.minZoom, widget.maxZoom);
    _mapController.move(_mapController.camera.center, newZoom);
  }

  void _zoomOut() {
    final currentZoom = _mapController.camera.zoom;
    final newZoom = (currentZoom - 1).clamp(widget.minZoom, widget.maxZoom);
    _mapController.move(_mapController.camera.center, newZoom);
  }

  Widget _buildZoomControls() {
    return Positioned(
      right: 16,
      bottom: 100,
      child: Column(
        children: [
          FloatingActionButton(
            mini: true,
            heroTag: "zoom_in",
            onPressed: _zoomIn,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            mini: true,
            heroTag: "zoom_out", 
            onPressed: _zoomOut,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultMarker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.location_on,
        color: Colors.white,
        size: 24,
      ),
    );
  }

  MapOptions _buildMapOptions() {
    if (widget.customMapOptions != null) {
      return widget.customMapOptions!;
    }

    return MapOptions(
      initialCenter: _currentCenter,
      initialZoom: widget.initialZoom,
      minZoom: widget.minZoom,
      maxZoom: widget.maxZoom,
      onTap: widget.interactive ? _onMapTap : null,
      interactionOptions: InteractionOptions(
        flags: widget.interactive 
            ? InteractiveFlag.all 
            : InteractiveFlag.none,
      ),
    );
  }

  TileLayer _buildTileLayer() {
    return TileLayer(
      urlTemplate: widget.tileUrlTemplate ?? 
          'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
      subdomains: widget.tileSubdomains ?? const ['a', 'b', 'c', 'd'],
      userAgentPackageName: widget.userAgent ?? 'com.example.location_picker',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.showAddressSearch)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: AddressSearchWidget(
              onLocationSelected: _onAddressSelected,
              searchManager: _searchManager,
              placeholder: 'Enter address or coordinates',
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: _buildMapOptions(),
                children: [
                  _buildTileLayer(),
                  if (_currentMarker != null)
                    MarkerLayer(markers: [_currentMarker!]),
                ],
              ),
              if (widget.showZoomControls && widget.interactive)
                _buildZoomControls(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Simplified map picker for basic use cases
class SimpleMapPicker extends StatelessWidget {
  final Function(LatLng) onLocationSelected;
  final LatLng? initialCenter;
  final bool showAddressSearch;

  const SimpleMapPicker({
    super.key,
    required this.onLocationSelected,
    this.initialCenter,
    this.showAddressSearch = true,
  });

  @override
  Widget build(BuildContext context) {
    return MapPickerWidget(
      onLocationSelected: (position, suggestion) => onLocationSelected(position),
      initialCenter: initialCenter ?? const LatLng(55.7558, 37.6173),
      showAddressSearch: showAddressSearch,
    );
  }
}

/// Map picker with custom styling
class StyledMapPicker extends StatelessWidget {
  final Function(LatLng, SearchSuggestion?) onLocationSelected;
  final LatLng initialCenter;
  final Widget markerWidget;
  final String tileUrlTemplate;
  final LocationSearchManager? searchManager;

  const StyledMapPicker({
    super.key,
    required this.onLocationSelected,
    required this.initialCenter,
    required this.markerWidget,
    required this.tileUrlTemplate,
    this.searchManager,
  });

  @override
  Widget build(BuildContext context) {
    return MapPickerWidget(
      onLocationSelected: onLocationSelected,
      initialCenter: initialCenter,
      markerWidget: markerWidget,
      tileUrlTemplate: tileUrlTemplate,
      searchManager: searchManager,
    );
  }
}

/// Read-only map display widget
class MapDisplayWidget extends StatelessWidget {
  final LatLng center;
  final double zoom;
  final Marker? marker;
  final String? tileUrlTemplate;
  final List<String>? tileSubdomains;

  const MapDisplayWidget({
    super.key,
    required this.center,
    this.zoom = 15.0,
    this.marker,
    this.tileUrlTemplate,
    this.tileSubdomains,
  });

  @override
  Widget build(BuildContext context) {
    return MapPickerWidget(
      onLocationSelected: (_, __) {}, // No-op for read-only
      initialCenter: center,
      initialZoom: zoom,
      showAddressSearch: false,
      interactive: false,
      tileUrlTemplate: tileUrlTemplate,
      tileSubdomains: tileSubdomains,
      markerWidget: marker?.child,
    );
  }
}