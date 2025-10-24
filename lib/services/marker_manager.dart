import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Manages markers on the map with animations and styling
class MarkerManager {
  final List<Marker> _markers = [];
  final Map<String, MarkerStyle> _styles = {};
  
  /// Get all current markers
  List<Marker> get markers => List.unmodifiable(_markers);
  
  /// Add a marker with optional styling
  void addMarker({
    required String id,
    required LatLng position,
    Widget? child,
    MarkerStyle? style,
    double width = 40,
    double height = 40,
  }) {
    // Remove existing marker with same ID
    removeMarker(id);
    
    final markerStyle = style ?? MarkerStyle.defaultStyle;
    _styles[id] = markerStyle;
    
    final marker = Marker(
      point: position,
      width: width,
      height: height,
      child: child ?? _buildStyledMarker(markerStyle),
    );
    
    _markers.add(marker);
  }
  
  /// Remove marker by ID
  void removeMarker(String id) {
    _markers.removeWhere((marker) => _getMarkerId(marker) == id);
    _styles.remove(id);
  }
  
  /// Update marker position
  void updateMarkerPosition(String id, LatLng newPosition) {
    final index = _markers.indexWhere((marker) => _getMarkerId(marker) == id);
    if (index != -1) {
      final oldMarker = _markers[index];
      final newMarker = Marker(
        point: newPosition,
        width: oldMarker.width,
        height: oldMarker.height,
        child: oldMarker.child,
      );
      _markers[index] = newMarker;
    }
  }
  
  /// Clear all markers
  void clearMarkers() {
    _markers.clear();
    _styles.clear();
  }
  
  /// Get marker by ID
  Marker? getMarker(String id) {
    try {
      return _markers.firstWhere((marker) => _getMarkerId(marker) == id);
    } catch (e) {
      return null;
    }
  }
  
  /// Check if marker exists
  bool hasMarker(String id) {
    return _markers.any((marker) => _getMarkerId(marker) == id);
  }
  
  /// Get marker count
  int get markerCount => _markers.length;
  
  Widget _buildStyledMarker(MarkerStyle style) {
    return Container(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        shape: style.shape == MarkerShape.circle 
            ? BoxShape.circle 
            : BoxShape.rectangle,
        borderRadius: style.shape == MarkerShape.rounded
            ? BorderRadius.circular(style.borderRadius)
            : null,
        border: style.borderWidth > 0
            ? Border.all(
                color: style.borderColor,
                width: style.borderWidth,
              )
            : null,
        boxShadow: style.showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Icon(
        style.icon,
        color: style.iconColor,
        size: style.iconSize,
      ),
    );
  }
  
  String _getMarkerId(Marker marker) {
    // In a real implementation, you'd store the ID with the marker
    // For now, use position as a simple identifier
    return '${marker.point.latitude}_${marker.point.longitude}';
  }
}

/// Animated marker manager with transition effects
class AnimatedMarkerManager extends MarkerManager {
  final Map<String, AnimationController> _animationControllers = {};
  final TickerProvider _tickerProvider;
  
  AnimatedMarkerManager(this._tickerProvider);
  
  /// Add marker with animation
  void addAnimatedMarker({
    required String id,
    required LatLng position,
    Widget? child,
    MarkerStyle? style,
    double width = 40,
    double height = 40,
    MarkerAnimation animation = MarkerAnimation.scale,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    // Remove existing marker and animation
    removeAnimatedMarker(id);
    
    final markerStyle = style ?? MarkerStyle.defaultStyle;
    _styles[id] = markerStyle;
    
    // Create animation controller
    final controller = AnimationController(
      duration: duration,
      vsync: _tickerProvider,
    );
    _animationControllers[id] = controller;
    
    // Create animated widget
    final animatedChild = _buildAnimatedMarker(
      id,
      child ?? _buildStyledMarker(markerStyle),
      animation,
      controller,
    );
    
    final marker = Marker(
      point: position,
      width: width,
      height: height,
      child: animatedChild,
    );
    
    _markers.add(marker);
    
    // Start animation
    controller.forward();
  }
  
  /// Remove animated marker
  void removeAnimatedMarker(String id) {
    final controller = _animationControllers[id];
    if (controller != null) {
      controller.dispose();
      _animationControllers.remove(id);
    }
    removeMarker(id);
  }
  
  /// Animate marker to new position
  Future<void> animateMarkerToPosition(
    String id,
    LatLng newPosition, {
    Duration duration = const Duration(milliseconds: 500),
  }) async {
    final marker = getMarker(id);
    if (marker == null) return;
    
    final controller = AnimationController(
      duration: duration,
      vsync: _tickerProvider,
    );
    
    final animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    ));
    
    final startPosition = marker.point;
    
    animation.addListener(() {
      final t = animation.value;
      final currentLat = startPosition.latitude + 
          (newPosition.latitude - startPosition.latitude) * t;
      final currentLng = startPosition.longitude + 
          (newPosition.longitude - startPosition.longitude) * t;
      
      updateMarkerPosition(id, LatLng(currentLat, currentLng));
    });
    
    await controller.forward();
    controller.dispose();
  }
  
  Widget _buildAnimatedMarker(
    String id,
    Widget child,
    MarkerAnimation animation,
    AnimationController controller,
  ) {
    switch (animation) {
      case MarkerAnimation.scale:
        return ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          ),
          child: child,
        );
      case MarkerAnimation.fade:
        return FadeTransition(
          opacity: controller,
          child: child,
        );
      case MarkerAnimation.slideUp:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: controller,
            curve: Curves.easeOut,
          )),
          child: child,
        );
      case MarkerAnimation.bounce:
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            final bounceValue = Curves.bounceOut.transform(controller.value);
            return Transform.scale(
              scale: bounceValue,
              child: child,
            );
          },
          child: child,
        );
    }
  }
  
  @override
  void clearMarkers() {
    // Dispose all animation controllers
    for (final controller in _animationControllers.values) {
      controller.dispose();
    }
    _animationControllers.clear();
    super.clearMarkers();
  }
  
  /// Dispose all resources
  void dispose() {
    clearMarkers();
  }
}

/// Marker styling configuration
class MarkerStyle {
  final Color backgroundColor;
  final Color iconColor;
  final Color borderColor;
  final double borderWidth;
  final IconData icon;
  final double iconSize;
  final MarkerShape shape;
  final double borderRadius;
  final bool showShadow;
  
  const MarkerStyle({
    this.backgroundColor = Colors.red,
    this.iconColor = Colors.white,
    this.borderColor = Colors.white,
    this.borderWidth = 0,
    this.icon = Icons.location_on,
    this.iconSize = 24,
    this.shape = MarkerShape.circle,
    this.borderRadius = 8,
    this.showShadow = true,
  });
  
  static const MarkerStyle defaultStyle = MarkerStyle();
  
  static const MarkerStyle primaryStyle = MarkerStyle(
    backgroundColor: Colors.blue,
    icon: Icons.place,
  );
  
  static const MarkerStyle secondaryStyle = MarkerStyle(
    backgroundColor: Colors.green,
    icon: Icons.location_pin,
  );
  
  static const MarkerStyle warningStyle = MarkerStyle(
    backgroundColor: Colors.orange,
    icon: Icons.warning,
  );
  
  static const MarkerStyle errorStyle = MarkerStyle(
    backgroundColor: Colors.red,
    icon: Icons.error,
  );
}

/// Marker shape options
enum MarkerShape {
  circle,
  square,
  rounded,
}

/// Marker animation types
enum MarkerAnimation {
  scale,
  fade,
  slideUp,
  bounce,
}

/// Marker cluster manager for handling multiple markers in close proximity
class MarkerClusterManager {
  final double clusterRadius;
  final int minClusterSize;
  
  MarkerClusterManager({
    this.clusterRadius = 50.0,
    this.minClusterSize = 2,
  });
  
  /// Group markers into clusters based on proximity
  List<MarkerCluster> clusterMarkers(List<Marker> markers, double zoom) {
    final clusters = <MarkerCluster>[];
    final processed = List.filled(markers.length, false);
    
    for (int i = 0; i < markers.length; i++) {
      if (processed[i]) continue;
      
      final cluster = MarkerCluster(markers[i]);
      processed[i] = true;
      
      // Find nearby markers
      for (int j = i + 1; j < markers.length; j++) {
        if (processed[j]) continue;
        
        final distance = _calculatePixelDistance(
          markers[i].point,
          markers[j].point,
          zoom,
        );
        
        if (distance <= clusterRadius) {
          cluster.addMarker(markers[j]);
          processed[j] = true;
        }
      }
      
      clusters.add(cluster);
    }
    
    return clusters;
  }
  
  double _calculatePixelDistance(LatLng point1, LatLng point2, double zoom) {
    // Simplified pixel distance calculation
    // In a real implementation, use proper map projection
    const earthRadius = 6371000; // meters
    final scale = 256 * (1 << zoom.round()) / (2 * 3.14159 * earthRadius);
    
    final dx = (point2.longitude - point1.longitude) * scale;
    final dy = (point2.latitude - point1.latitude) * scale;
    
    return (dx * dx + dy * dy).abs();
  }
}

/// Represents a cluster of markers
class MarkerCluster {
  final List<Marker> markers = [];
  
  MarkerCluster(Marker initialMarker) {
    markers.add(initialMarker);
  }
  
  void addMarker(Marker marker) {
    markers.add(marker);
  }
  
  LatLng get center {
    double lat = 0;
    double lng = 0;
    
    for (final marker in markers) {
      lat += marker.point.latitude;
      lng += marker.point.longitude;
    }
    
    return LatLng(lat / markers.length, lng / markers.length);
  }
  
  int get size => markers.length;
  
  bool get isSingleMarker => markers.length == 1;
}