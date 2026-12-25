import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fuel/screens/order_page.dart';
import 'package:fuel/services/osm_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class OpenStreetMapPetrolPage extends StatefulWidget {
  const OpenStreetMapPetrolPage({super.key});

  @override
  State<OpenStreetMapPetrolPage> createState() =>
      _OpenStreetMapPetrolPageState();
}

class _OpenStreetMapPetrolPageState extends State<OpenStreetMapPetrolPage>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();

  LatLng _currentPosition = const LatLng(13.0827, 80.2707); // Default fallback: Chennai
  bool _isLoadingLocation = true;
  bool _isLoadingBunks = false;

  double _radiusKm = 7.0;
  String _selectedBrandFilter = "All";
  final List<String> _brandFilters = ["All", "IndianOil", "HP", "Bharat Petroleum", "Shell", "Reliance"];

  final List<Map<String, dynamic>> _allPetrolData = [];
  List<Map<String, dynamic>> _filteredPetrolData = [];
  Map<String, dynamic>? _selectedBunk;

  StreamSubscription<Position>? _posSub;
  Timer? _debounceTimer;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  // ================= LOCATION INITIALIZATION =================
  Future<void> _initLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _isLoadingLocation = false);
        }
        _loadPetrolBunks();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          final allow = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.location_on, color: Colors.deepOrange),
                  SizedBox(width: 8),
                  Text("Location Permission"),
                ],
              ),
              content: const Text(
                "FuelGo needs your device location to find nearby petrol stations from OpenStreetMap and display route lines for this demo.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Not Now"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text("Allow"),
                ),
              ],
            ),
          );
          if (allow == true) {
            permission = await Geolocator.requestPermission();
          }
        }
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        if (mounted) {
          setState(() => _isLoadingLocation = false);
        }
        _loadPetrolBunks();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (mounted) {
        setState(() {
          _currentPosition = LatLng(pos.latitude, pos.longitude);
          _isLoadingLocation = false;
        });
      }

      _animatedMapMove(_currentPosition, 15.0);
      await _loadPetrolBunks();

      _posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 30,
        ),
      ).listen((pos) {
        if (mounted) {
          setState(() {
            _currentPosition = LatLng(pos.latitude, pos.longitude);
          });
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
      _loadPetrolBunks();
    }
  }

  // ================= SMOOTH CAMERA ANIMATION =================
  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final latTween = Tween<double>(
      begin: _mapController.camera.center.latitude,
      end: destLocation.latitude,
    );
    final lngTween = Tween<double>(
      begin: _mapController.camera.center.longitude,
      end: destLocation.longitude,
    );
    final zoomTween = Tween<double>(
      begin: _mapController.camera.zoom,
      end: destZoom,
    );

    final animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    final animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.fastOutSlowIn,
    );

    animationController.addListener(() {
      _mapController.move(
        LatLng(
          latTween.evaluate(animation),
          lngTween.evaluate(animation),
        ),
        zoomTween.evaluate(animation),
      );
    });

    animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        animationController.dispose();
      }
    });

    animationController.forward();
  }

  // ================= LOAD ONLY PETROL STATIONS (OVERPASS & NOMINATIM) =================
  Future<void> _loadPetrolBunks() async {
    if (!mounted) return;
    setState(() => _isLoadingBunks = true);

    try {
      List<Map<String, dynamic>> rawBunks = await OsmService.fetchOverpassPetrolBunks(
        lat: _currentPosition.latitude,
        lon: _currentPosition.longitude,
        radiusKm: _radiusKm,
      );

      if (rawBunks.isEmpty) {
        rawBunks = await OsmService.fetchNominatimFuelFallback(
          lat: _currentPosition.latitude,
          lon: _currentPosition.longitude,
          radiusKm: _radiusKm,
        );
      }

      final List<Map<String, dynamic>> parsedBunks = [];
      for (var b in rawBunks) {
        final rawName = b['name']?.toString() ?? "Fuel Station";
        final brand = _detectBrand(rawName);
        parsedBunks.add({
          'name': _cleanStationName(rawName, brand),
          'brand': brand,
          'lat': (b['lat'] as num).toDouble(),
          'lon': (b['lon'] as num).toDouble(),
          'street': b['street'] ?? "Nearby station (OSM)",
          'isOpen24': b['isOpen24'] ?? true,
        });
      }

      if (mounted) {
        setState(() {
          _allPetrolData.clear();
          _allPetrolData.addAll(parsedBunks);
          _applyFilters();
          _isLoadingBunks = false;
        });
      }
    } on OsmServiceException catch (e) {
      if (mounted) {
        setState(() => _isLoadingBunks = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: "Retry",
              onPressed: _loadPetrolBunks,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingBunks = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Unable to load stations. Please check your connection and try again later."),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  String _detectBrand(String name) {
    final lower = name.toLowerCase();
    if (lower.contains("indian oil") || lower.contains("indianoil") || lower.contains("iocl")) {
      return "IndianOil";
    }
    if (lower.contains("hp") || lower.contains("hindustan petroleum")) {
      return "HP";
    }
    if (lower.contains("bharat") || lower.contains("bpcl")) {
      return "Bharat Petroleum";
    }
    if (lower.contains("shell")) {
      return "Shell";
    }
    if (lower.contains("reliance") || lower.contains("jio-bp")) {
      return "Reliance";
    }
    if (lower.contains("nayara") || lower.contains("essar")) {
      return "Nayara";
    }
    return "Fuel Station";
  }

  String _cleanStationName(String name, String brand) {
    if (name.trim().isEmpty || name.toLowerCase() == "fuel station") {
      return brand == "Fuel Station" ? "Petrol Station" : "$brand Petrol Station";
    }
    return name;
  }

  // ================= FILTER & SEARCH =================
  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    _filteredPetrolData = _allPetrolData.where((bunk) {
      final name = bunk['name'].toString().toLowerCase();
      final brand = bunk['brand'].toString().toLowerCase();
      final matchesQuery = query.isEmpty || name.contains(query) || brand.contains(query);

      final matchesBrand = _selectedBrandFilter == "All" ||
          brand.contains(_selectedBrandFilter.toLowerCase()) ||
          name.contains(_selectedBrandFilter.toLowerCase());

      return matchesQuery && matchesBrand;
    }).toList();
  }

  // ================= ON TAP PETROL STATION =================
  void _onPetrolPumpTapped(Map<String, dynamic> bunk) {
    setState(() {
      _selectedBunk = bunk;
    });

    final target = LatLng(bunk['lat'], bunk['lon']);
    // Smoothly animate map directly to selected station
    _animatedMapMove(target, 16.5);
  }

  double _getDistanceInKm(double lat, double lon) {
    final distanceInMeters = Geolocator.distanceBetween(
      _currentPosition.latitude,
      _currentPosition.longitude,
      lat,
      lon,
    );
    return distanceInMeters / 1000.0;
  }

  int _getEstimatedMinutes(double distanceKm) {
    // Approx 25 km/h urban speed + 5 min prep
    final mins = ((distanceKm / 25.0) * 60).round() + 5;
    return math.max(mins, 8);
  }

  Color _getBrandColor(String brand) {
    final lower = brand.toLowerCase();
    if (lower.contains("indianoil")) return const Color(0xFFFF6600);
    if (lower.contains("hp")) return const Color(0xFF005696);
    if (lower.contains("bharat") || lower.contains("bpcl")) return const Color(0xFF008080);
    if (lower.contains("shell")) return const Color(0xFFFFD500);
    if (lower.contains("reliance")) return const Color(0xFF007ACC);
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final markers = <Marker>[
      // User location marker with ripple effect
      Marker(
        point: _currentPosition,
        width: 50,
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withValues(alpha: 0.22),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Petrol station markers
      ..._filteredPetrolData.map((bunk) {
        final isSelected = _selectedBunk == bunk;
        final brandColor = _getBrandColor(bunk['brand'] ?? "");

        return Marker(
          width: isSelected ? 56 : 42,
          height: isSelected ? 56 : 42,
          point: LatLng(bunk['lat'], bunk['lon']),
          child: GestureDetector(
            onTap: () => _onPetrolPumpTapped(bunk),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: isSelected ? Colors.redAccent : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : brandColor,
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isSelected ? Colors.redAccent : Colors.black).withValues(alpha: 0.35),
                    blurRadius: isSelected ? 12 : 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.local_gas_station_rounded,
                color: isSelected ? Colors.white : brandColor,
                size: isSelected ? 30 : 24,
              ),
            ),
          ),
        );
      }),
    ];

    // Build route polyline if a station is selected
    final List<Polyline> polylines = [];
    if (_selectedBunk != null) {
      polylines.add(
        Polyline(
          points: [
            _currentPosition,
            LatLng(_selectedBunk!['lat'], _selectedBunk!['lon']),
          ],
          strokeWidth: 4.0,
          color: Colors.deepOrange,
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // 🗺 FLUTTER MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: 15.0,
              minZoom: 4.0,
              maxZoom: 18.5,
              onTap: (_, __) {
                if (_selectedBunk != null) {
                  setState(() => _selectedBunk = null);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: isDark
                    ? "https://cartodb-basemaps-a.global.ssl.fastly.net/dark_all/{z}/{x}/{y}.png"
                    : "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.fuelgo.app',
                maxZoom: 19,
              ),
              if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
              MarkerLayer(markers: markers),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    '© OpenStreetMap contributors',
                    onTap: () async {
                      final uri = Uri.parse('https://www.openstreetmap.org/copyright');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                  if (isDark)
                    const TextSourceAttribution(
                      '© CARTO',
                    ),
                ],
              ),
            ],
          ),

          // 🔝 TOP OVERLAY: SEARCH & BRAND CHIPS
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 14,
            right: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Search Box
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) {
                      OsmService.debounce(() {
                        if (mounted) {
                          setState(() {
                            _applyFilters();
                          });
                        }
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search petrol pump (e.g., IndianOil, Shell)...",
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      prefixIcon: const Icon(Icons.search, color: Colors.deepOrange),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _applyFilters());
                              },
                            )
                          : (_isLoadingBunks
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.deepOrange,
                                    ),
                                  ),
                                )
                              : null),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Brand Filter Chips
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _brandFilters.length,
                    itemBuilder: (context, index) {
                      final brand = _brandFilters[index];
                      final isSelected = _selectedBrandFilter == brand;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(brand),
                          selected: isSelected,
                          selectedColor: Colors.deepOrange,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                          backgroundColor:
                              isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          elevation: 2,
                          pressElevation: 4,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.transparent
                                  : (isDark ? Colors.white12 : Colors.black12),
                            ),
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedBrandFilter = brand;
                              _applyFilters();
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black54 : Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Brand names are shown only to describe stations found on OpenStreetMap",
                    style: TextStyle(
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // 📍 RIGHT ACTION BUTTONS (Location, Radius, Refresh)
          Positioned(
            right: 16,
            bottom: _selectedBunk != null ? 310 : 95,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Radius control button
                FloatingActionButton.small(
                  heroTag: "radius_btn",
                  backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
                  foregroundColor: Colors.deepOrange,
                  elevation: 4,
                  onPressed: () => _showRadiusDialog(),
                  child: Text(
                    "${_radiusKm.toInt()}k",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 10),

                // Refresh Bunks button
                FloatingActionButton.small(
                  heroTag: "refresh_btn",
                  backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
                  foregroundColor: Colors.deepOrange,
                  elevation: 4,
                  onPressed: _loadPetrolBunks,
                  child: const Icon(Icons.refresh),
                ),
                const SizedBox(height: 10),

                // Center Current Location button
                FloatingActionButton(
                  heroTag: "center_gps_btn",
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  onPressed: () {
                    _animatedMapMove(_currentPosition, 16.0);
                  },
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),

          // ⛽ SELECTED PETROL STATION DETAIL CARD (NAVIGATES & ORDERS)
          if (_selectedBunk != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 95,
              child: _buildStationDetailCard(_selectedBunk!, isDark),
            ),

          // 🔄 INITIAL FULLSCREEN LOADER
          if (_isLoadingLocation)
            Container(
              color: Colors.black.withValues(alpha: 0.45),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.deepOrange),
                        SizedBox(height: 14),
                        Text(
                          "Locating nearest petrol stations...",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ================= STATION DETAIL CARD =================
  Widget _buildStationDetailCard(Map<String, dynamic> bunk, bool isDark) {
    final distanceKm = _getDistanceInKm(bunk['lat'], bunk['lon']);
    final estMinutes = _getEstimatedMinutes(distanceKm);
    final brandColor = _getBrandColor(bunk['brand'] ?? "");

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.local_gas_station_rounded,
                  color: brandColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bunk['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      bunk['street'] ?? "Verified Fuel Station",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () {
                  setState(() => _selectedBunk = null);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Distance and estimated time badges
          Row(
            children: [
              _buildBadge(
                icon: Icons.directions_car_filled,
                label: "${distanceKm.toStringAsFixed(1)} km away",
                color: Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildBadge(
                icon: Icons.access_time_filled,
                label: "~$estMinutes mins delivery",
                color: Colors.green,
              ),
              const Spacer(),
              if (bunk['isOpen24'] == true)
                _buildBadge(
                  icon: Icons.check_circle,
                  label: "Open 24/7",
                  color: Colors.teal,
                ),
            ],
          ),

          const SizedBox(height: 14),

          // ACTION BUTTONS: Order Fuel & Center/Navigate
          Row(
            children: [
              // Zoom in / Focus button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: const BorderSide(color: Colors.deepOrange),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onPressed: () {
                  _animatedMapMove(LatLng(bunk['lat'], bunk['lon']), 17.5);
                },
                icon: const Icon(Icons.navigation, color: Colors.deepOrange, size: 18),
                label: const Text(
                  "Focus",
                  style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),

              // Order Fuel button
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FuelOrderPage(bunk: bunk),
                      ),
                    );
                  },
                  icon: const Icon(Icons.local_shipping_rounded, size: 20),
                  label: const Text(
                    "Order Fuel (Demo Simulation)",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ================= RADIUS SELECTOR DIALOG =================
  void _showRadiusDialog() {
    double tempRadius = _radiusKm;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Search Radius",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Show petrol stations within ${tempRadius.toInt()} km",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Slider(
                    value: tempRadius,
                    min: 2,
                    max: 25,
                    divisions: 23,
                    activeColor: Colors.deepOrange,
                    label: "${tempRadius.toInt()} km",
                    onChanged: (val) {
                      setModalState(() => tempRadius = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          _radiusKm = tempRadius;
                        });
                        _loadPetrolBunks();
                      },
                      child: const Text("Apply Radius"),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}
