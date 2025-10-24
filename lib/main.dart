import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: LocationPickerPage()));

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final MapController _mapController = MapController();
  final TextEditingController _controller = TextEditingController();
  LatLng _center = const LatLng(55.7558, 37.6173); // Москва
  Marker? _marker;

  List<Map<String, dynamic>> _suggestions = [];
  bool _loading = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// 🔍 Поиск адресов (автодополнение)
  Future<void> _getSuggestions(String query) async {
    if (query.length < 3) {
      setState(() => _suggestions = []);
      return;
    }

    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=json&q=$query&addressdetails=1&limit=5');
    final response =
    await http.get(url, headers: {'User-Agent': 'FlutterMapAutocomplete/1.0'});

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        _suggestions = data
            .map((e) => {
          'display': e['display_name'],
          'lat': double.parse(e['lat']),
          'lon': double.parse(e['lon']),
        })
            .toList();
      });
    }
  }

  /// 📍 Выбор адреса из списка
  void _selectSuggestion(Map<String, dynamic> place) {
    final pos = LatLng(place['lat'], place['lon']);
    _controller.text = place['display'];
    _focusNode.unfocus();
    setState(() {
      _suggestions = [];
      _marker = Marker(
        point: pos,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
      );
      _center = pos;
    });
    _mapController.move(pos, 15);
  }

  /// 📌 Установка точки по тапу
  void _onMapTap(TapPosition tap, LatLng pos) {
    setState(() {
      _marker = Marker(
        point: pos,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
      );
    });
    _controller.text =
    '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Выбор местоположения')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(
              children: [
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Введите адрес или координаты',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: _getSuggestions,
                ),
                if (_suggestions.isNotEmpty)
                  Positioned(
                    top: 55,
                    left: 0,
                    right: 0,
                    child: Card(
                      elevation: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _suggestions.length,
                        itemBuilder: (context, index) {
                          final place = _suggestions[index];
                          return ListTile(
                            title: Text(place['display']),
                            onTap: () => _selectSuggestion(place),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 12,
                onTap: _onMapTap,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.example.location_picker',
                ),
                if (_marker != null) MarkerLayer(markers: [_marker!]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
