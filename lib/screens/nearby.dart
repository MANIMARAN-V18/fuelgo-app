import 'package:flutter/material.dart';
import 'package:fuel/screens/order_page.dart';
import 'package:fuel/services/osm_service.dart';
import 'package:geolocator/geolocator.dart';

class NearbyBunksBottomSheet extends StatefulWidget {
  const NearbyBunksBottomSheet({super.key});

  @override
  State<NearbyBunksBottomSheet> createState() => _NearbyBunksBottomSheetState();
}

class _NearbyBunksBottomSheetState extends State<NearbyBunksBottomSheet> {
  Position? currentPosition;
  bool loading = true;
  String? errorMessage;
  List<Map<String, dynamic>> bunkList = [];

  @override
  void initState() {
    super.initState();
    loadNearbyBunks();
  }

  // ================= LOAD PETROL BUNKS =================
  Future<void> loadNearbyBunks() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() {
          errorMessage = "Location services are disabled.";
          loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        if (mounted) setState(() {
          errorMessage = "Location permission is required to find nearby stations.";
          loading = false;
        });
        return;
      }

      currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      List<Map<String, dynamic>> rawList = await OsmService.fetchOverpassPetrolBunks(
        lat: currentPosition!.latitude,
        lon: currentPosition!.longitude,
        radiusKm: 10.0,
      );

      if (rawList.isEmpty) {
        rawList = await OsmService.fetchNominatimFuelFallback(
          lat: currentPosition!.latitude,
          lon: currentPosition!.longitude,
          radiusKm: 10.0,
        );
      }

      if (mounted) {
        setState(() {
          bunkList = rawList.take(10).toList();
          loading = false;
          errorMessage = null;
        });
      }
    } on OsmServiceException catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.message;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          errorMessage = "Unable to load stations. Please check your connection and try again later.";
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.info_outline, size: 50, color: Colors.amber),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            setState(() => loading = true);
                            loadNearbyBunks();
                          },
                          child: const Text("Try Again"),
                        ),
                      ],
                    ),
                  ),
                )
              : bunkList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.local_gas_station_outlined,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "No Nearby Petrol Stations Found",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TOP DRAG HANDLE
                        Center(
                          child: Container(
                            width: 50,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Center(
                          child: Text(
                            "Nearby Petrol Stations (from OpenStreetMap)",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // LIST
                        Expanded(
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: bunkList.length,
                            itemBuilder: (context, index) {
                              final bunk = bunkList[index];

                              final name = bunk['name']?.toString() ?? "Petrol Station";
                              final lat = (bunk['lat'] as num?)?.toDouble() ?? 0.0;
                              final lon = (bunk['lon'] as num?)?.toDouble() ?? 0.0;

                              double distance = 0.0;
                              if (currentPosition != null && lat != 0.0 && lon != 0.0) {
                                distance = Geolocator.distanceBetween(
                                  currentPosition!.latitude,
                                  currentPosition!.longitude,
                                  lat,
                                  lon,
                                );
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF2A2A2A)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.deepOrange
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Icon(
                                            Icons.local_gas_station,
                                            color: Colors.deepOrange,
                                            size: 28,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                name,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "${(distance / 1000).toStringAsFixed(2)} km away",
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.deepOrange,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => FuelOrderPage(
                                                bunk: {
                                                  "name": name,
                                                  "lat": lat,
                                                  "lon": lon,
                                                },
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.local_shipping,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          "Order Fuel (Demo Simulation)",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}