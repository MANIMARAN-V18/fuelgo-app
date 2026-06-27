import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fuel/screens/order_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OpenStreetMapPetrolPage extends StatefulWidget {
  const OpenStreetMapPetrolPage({super.key});

  @override
  State<OpenStreetMapPetrolPage> createState() =>
      _OpenStreetMapPetrolPageState();
}

class _OpenStreetMapPetrolPageState extends State<OpenStreetMapPetrolPage> {
  final MapController _mapController = MapController();

  LatLng _currentPosition = const LatLng(13.0827, 80.2707);
  LatLng _mapCenter = const LatLng(13.0827, 80.2707);

  double _zoom = 15;
  bool _followUser = false;

  double _radiusKm = 5;

  final List<Map<String, dynamic>> _petrolData = [];
  List<Marker> _petrolMarkers = [];

  StreamSubscription<Position>? _posSub;
  final TextEditingController _searchController = TextEditingController();

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  // ================= LOCATION =================
  Future<void> _initLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );

    _currentPosition = LatLng(pos.latitude, pos.longitude);
    _mapCenter = _currentPosition;

    _mapController.move(_mapCenter, 16);

    await _loadPetrolBunks();

    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 25,
      ),
    ).listen((pos) {
      _currentPosition = LatLng(pos.latitude, pos.longitude);
      setState(() {});
    });
  }

  // ================= PETROL BUNKS =================
 Future<void> _loadPetrolBunks() async {
  try {
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search"
      "?q=petrol+bunk"
      "&format=json"
      "&limit=50"
      "&addressdetails=1"
      "&bounded=1"
      "&viewbox="
      "${_currentPosition.longitude - 0.15},"
      "${_currentPosition.latitude + 0.15},"
      "${_currentPosition.longitude + 0.15},"
      "${_currentPosition.latitude - 0.15}",
    );

    final response = await http.get(
      url,
      headers: {
        "User-Agent": "FuelDeliveryApp/1.0",
      },
    );

    print("STATUS => ${response.statusCode}");

    if (response.statusCode != 200) {
      print("API FAILED");
      return;
    }

    final List data = jsonDecode(response.body);

    _petrolData.clear();

    for (var e in data) {
      final lat = double.tryParse(e["lat"]);
      final lon = double.tryParse(e["lon"]);

      if (lat == null || lon == null) {
        continue;
      }

      _petrolData.add({
        "name": e["display_name"] ?? "Petrol Bunk",
        "lat": lat,
        "lon": lon,
      });
    }

    print(
      "TOTAL PETROL BUNKS => ${_petrolData.length}",
    );

    _buildMarkers();
  } catch (e) {
    print("PETROL ERROR => $e");
  }
}
  // ================= MARKERS =================
  void _buildMarkers([String query = ""]) {
    _petrolMarkers = _petrolData
        .where((e) =>
            e['name'].toLowerCase().contains(query.toLowerCase()))
        .map((bunk) => Marker(
              width: 44,
              height: 44,
              point: LatLng(bunk['lat'], bunk['lon']),
              child: GestureDetector(
                onTap: () => _showBunkDetails(bunk),
                child: const Icon(
                  Icons.local_gas_station,
                  color: Colors.red,
                  size: 36,
                ),
              ),
            ))
        .toList();

    setState(() {});
  }

  // ================= BOTTOM SHEET =================
  void _showBunkDetails(Map<String, dynamic> bunk) {
    final distance = Geolocator.distanceBetween(
      _currentPosition.latitude,
      _currentPosition.longitude,
      bunk['lat'],
      bunk['lon'],
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bunk['name'],
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text("📏 ${(distance / 1000).toStringAsFixed(2)} km away"),
            const SizedBox(height: 16),

            // ✅ ORDER BUTTON (CORRECT PLACE)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.local_shipping),
                label: const Text("Order Fuel"),
                onPressed: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FuelOrderPage(bunk: bunk),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepOrange,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: _zoom,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture) _followUser = false;
                _zoom = pos.zoom;
                _mapCenter = pos.center!;
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.petrolmap',
              ),
              MarkerLayer(
                markers: [
                  ..._petrolMarkers,
                  Marker(
                    point: _currentPosition,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.my_location,
                        color: Colors.blue, size: 28),
                  ),
                ],
              ),
            ],
          ),

          // 🔍 SEARCH BAR
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(30),
              child: TextField(
                controller: _searchController,
                onChanged: _buildMarkers,
                decoration: const InputDecoration(
                  hintText: "Search petrol bunk",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // 🎚 RADIUS SLIDER
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Card(
              elevation: 4,
              child: Column(
                children: [
                  Text("Search radius: ${_radiusKm.toInt()} km"),
                  Slider(
                    min: 2,
                    max: 20,
                    divisions: 18,
                    value: _radiusKm,
                    onChanged: (v) {
                      setState(() => _radiusKm = v);
                      _loadPetrolBunks();
                    },
                  ),
                ],
              ),
            ),
          ),

          // 🎯 MAP CONTROLS
          Positioned(
            right: 16,
            bottom: 110,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: "zoom_in",
                  child: const Icon(Icons.add),
                  onPressed: () =>
                      _mapController.move(_mapCenter, ++_zoom),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: "zoom_out",
                  child: const Icon(Icons.remove),
                  onPressed: () =>
                      _mapController.move(_mapCenter, --_zoom),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: "location",
                  child: const Icon(Icons.my_location),
                  onPressed: () {
                    _mapCenter = _currentPosition;
                    _mapController.move(_mapCenter, 18);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _posSub?.cancel();
    super.dispose();
  }
}
