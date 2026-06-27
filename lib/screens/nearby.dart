import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class NearbyBunksBottomSheet extends StatefulWidget {
  const NearbyBunksBottomSheet({super.key});

  @override
  State<NearbyBunksBottomSheet> createState() =>
      _NearbyBunksBottomSheetState();
}

class _NearbyBunksBottomSheetState
    extends State<NearbyBunksBottomSheet> {

  bool loading = true;

  List bunkList = [];

  Position? currentPosition;

  @override
  void initState() {
    super.initState();
    loadNearbyBunks();
  }

  // ================= LOAD PETROL BUNKS =================

  Future<void> loadNearbyBunks() async {

    try {

      // LOCATION SERVICE

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {

        setState(() {
          loading = false;
        });

        return;
      }

      // LOCATION PERMISSION

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {

        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {

        setState(() {
          loading = false;
        });

        return;
      }

      // CURRENT LOCATION

      currentPosition =
          await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // OVERPASS QUERY

      final query = """
[out:json][timeout:25];
(
  node["amenity"="fuel"](
    around:10000,
    ${currentPosition!.latitude},
    ${currentPosition!.longitude}
  );

  way["amenity"="fuel"](
    around:10000,
    ${currentPosition!.latitude},
    ${currentPosition!.longitude}
  );

  relation["amenity"="fuel"](
    around:10000,
    ${currentPosition!.latitude},
    ${currentPosition!.longitude}
  );
);
out center;
""";

      // API CALL

      final response = await http.get(

        Uri.parse(
          "https://overpass-api.de/api/interpreter?data=${Uri.encodeComponent(query)}",
        ),
      );

      print("STATUS => ${response.statusCode}");

      if (response.statusCode != 200) {

        print("API FAILED");

        setState(() {
          loading = false;
        });

        return;
      }

      final data = jsonDecode(response.body);

      bunkList = data['elements'] ?? [];

      print("TOTAL BUNKS => ${bunkList.length}");

      // TOP 5 ONLY

      if (bunkList.length > 5) {

        bunkList = bunkList.sublist(0, 5);
      }

      setState(() {
        loading = false;
      });

    } catch (e) {

      print("ERROR => $e");

      setState(() {
        loading = false;
      });
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    return Container(

      height: MediaQuery.of(context).size.height * 0.82,

      padding: const EdgeInsets.all(16),

      decoration: const BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      child: loading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : bunkList.isEmpty

              ? const Center(
                  child: Text(
                    "No Nearby Petrol Bunks Found",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )

              : Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // TOP BAR

                    Center(
                      child: Container(
                        width: 55,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // TITLE

                    const Center(
                      child: Text(
                        "Nearby Petrol Bunks",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // LIST

                    Expanded(

                      child: ListView.builder(

                        physics:
                            const BouncingScrollPhysics(),

                        itemCount: bunkList.length,

                        itemBuilder: (context, index) {

                          final bunk = bunkList[index];

                          final name =
                              bunk['tags']?['name'] ??
                              bunk['tags']?['brand'] ??
                              "Petrol Bunk";

                          final lat =
                              bunk['lat'] ??
                              bunk['center']?['lat'];

                          final lon =
                              bunk['lon'] ??
                              bunk['center']?['lon'];

                          final distance =
                              Geolocator.distanceBetween(
                            currentPosition!.latitude,
                            currentPosition!.longitude,
                            lat,
                            lon,
                          );

                          return Container(

                            margin:
                                const EdgeInsets.only(
                              bottom: 16,
                            ),

                            padding:
                                const EdgeInsets.all(16),

                            decoration: BoxDecoration(

                              color: Colors.white,

                              borderRadius:
                                  BorderRadius.circular(18),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.05),
                                  blurRadius: 10,
                                ),
                              ],
                            ),

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Row(
                                  children: [

                                    Container(

                                      padding:
                                          const EdgeInsets.all(12),

                                      decoration: BoxDecoration(
                                        color: Colors.redAccent
                                            .withOpacity(0.12),

                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),

                                      child: const Icon(
                                        Icons.local_gas_station,
                                        color: Colors.redAccent,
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

                                            style:
                                                const TextStyle(
                                              fontSize: 17,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          Text(
                                            "${(distance / 1000).toStringAsFixed(2)} km away",

                                            style:
                                                const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                Row(
                                  children: [

                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),

                                    const SizedBox(width: 6),

                                    Expanded(
                                      child: Text(
                                        "Latitude : $lat\nLongitude : $lon",

                                        style:
                                            const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                SizedBox(

                                  width: double.infinity,

                                  child:
                                      ElevatedButton.icon(

                                    style:
                                        ElevatedButton.styleFrom(

                                      backgroundColor:
                                          Colors.redAccent,

                                      padding:
                                          const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),

                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                    ),

                                    onPressed: () {

                                      ScaffoldMessenger.of(
                                              context)
                                          .showSnackBar(

                                        SnackBar(
                                          content: Text(
                                            "Fuel Ordered from $name",
                                          ),
                                        ),
                                      );
                                    },

                                    icon: const Icon(
                                      Icons.local_shipping,
                                      color: Colors.white,
                                    ),

                                    label: const Text(
                                      "Order Fuel",

                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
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