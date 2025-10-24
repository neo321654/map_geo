import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/search_suggestion.dart';
import '../models/location_search_state.dart';
import '../managers/location_search_manager.dart';
import 'suggestions_list_widget.dart';

/// Reusable address search widget with autocomplete functionality
class AddressSearchWidget extends StatefulWidget {
  /// Callback when a location is selected
  final Function(LatLng, SearchSuggestion?) onLocationSelected;
  
  /// Initial address text
  final String? initialAddress;
  
  /// Placeholder text for the search field
  final String? placeholder;
  
  /// Whether the widget is enabled
  final bool enabled;
  
  /// Text style for the input field
  final TextStyle? textStyle;
  
  /// Location search manager instance
  final LocationSearchManager searchManager;
  
  /// Custom decoration for the input field
  final InputDecoration? decoration;
  
  /// Whether to show suggestions overlay
  final bool showSuggestions;
  
  /// Maximum height for suggestions list
  final double maxSuggestionsHeight;

  const AddressSearchWidget({
    super.key,
    required this.onLocationSelected,
    required this.searchManager,
    this.initialAddress,
    this.placeholder,
    this.enabled = true,
    this.textStyle,
    this.decoration,
    this.showSuggestions = true,
    this.maxSuggestionsHeight = 200.0,
  });

  @override
  State<AddressSearchWidget> createState() => _AddressSearchWidgetState();
}

class _AddressSearchWidgetState extends State<AddressSearchWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAddress);
    _focusNode = FocusNode();
    
    // Listen to search manager state changes
    widget.searchManager.addListener(_onSearchStateChanged);
    
    // Listen to focus changes
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.searchManager.removeListener(_onSearchStateChanged);
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchStateChanged() {
    if (mounted) {
      setState(() {
        _showSuggestions = widget.showSuggestions && 
                          _focusNode.hasFocus && 
                          (widget.searchManager.suggestions.isNotEmpty || 
                           widget.searchManager.isLoading ||
                           widget.searchManager.errorMessage != null);
      });
    }
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {
        _showSuggestions = widget.showSuggestions && 
                          _focusNode.hasFocus && 
                          (widget.searchManager.suggestions.isNotEmpty || 
                           widget.searchManager.isLoading ||
                           widget.searchManager.errorMessage != null);
      });
    }
  }

  void _onTextChanged(String text) {
    widget.searchManager.searchAddress(text);
  }

  void _onSuggestionSelected(SearchSuggestion suggestion) {
    _controller.text = suggestion.displayName;
    _focusNode.unfocus();
    widget.searchManager.selectSuggestion(suggestion);
    widget.onLocationSelected(suggestion.coordinates, suggestion);
    
    setState(() {
      _showSuggestions = false;
    });
  }

  InputDecoration _buildDecoration() {
    final baseDecoration = widget.decoration ?? InputDecoration(
      hintText: widget.placeholder ?? _getLocalizedPlaceholder(),
      border: const OutlineInputBorder(),
      prefixIcon: const Icon(Icons.search),
    );

    // Add loading indicator as suffix if loading
    if (widget.searchManager.isLoading) {
      return baseDecoration.copyWith(
        suffixIcon: const SizedBox(
          width: 20,
          height: 20,
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return baseDecoration;
  }

  String _getLocalizedPlaceholder() {
    // In a real app, use proper localization
    return 'Enter address or coordinates';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          style: widget.textStyle,
          decoration: _buildDecoration(),
          onChanged: _onTextChanged,
          onSubmitted: (value) {
            // Handle direct coordinate input
            final coordinates = _parseCoordinates(value);
            if (coordinates != null) {
              widget.onLocationSelected(coordinates, null);
            }
          },
        ),
        if (_showSuggestions)
          Container(
            constraints: BoxConstraints(
              maxHeight: widget.maxSuggestionsHeight,
            ),
            child: SuggestionsListWidget(
              searchManager: widget.searchManager,
              onSuggestionSelected: _onSuggestionSelected,
            ),
          ),
      ],
    );
  }

  /// Parse coordinate string (e.g., "55.7558, 37.6173")
  LatLng? _parseCoordinates(String input) {
    final trimmed = input.trim();
    final parts = trimmed.split(',');
    
    if (parts.length == 2) {
      final lat = double.tryParse(parts[0].trim());
      final lon = double.tryParse(parts[1].trim());
      
      if (lat != null && lon != null && 
          SearchSuggestion.isValidCoordinate(lat, lon)) {
        return LatLng(lat, lon);
      }
    }
    
    return null;
  }
}

/// Simplified version for basic use cases
class SimpleAddressSearchWidget extends StatelessWidget {
  final Function(LatLng, SearchSuggestion?) onLocationSelected;
  final String? placeholder;
  final LocationSearchManager? searchManager;

  const SimpleAddressSearchWidget({
    super.key,
    required this.onLocationSelected,
    this.placeholder,
    this.searchManager,
  });

  @override
  Widget build(BuildContext context) {
    // Create default search manager if not provided
    final manager = searchManager ?? LocationSearchManagerFactory.create();
    
    return AddressSearchWidget(
      onLocationSelected: onLocationSelected,
      searchManager: manager,
      placeholder: placeholder,
    );
  }
}