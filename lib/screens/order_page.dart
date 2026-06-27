import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FuelOrderPage extends StatefulWidget {
  final Map<String, dynamic> bunk;

  const FuelOrderPage({super.key, required this.bunk});

  @override
  State<FuelOrderPage> createState() => _FuelOrderPageState();
}

class _FuelOrderPageState extends State<FuelOrderPage> {
  String _fuelType = "Petrol";
  double _quantity = 5;

  LatLng? _userLocation;
  bool _loadingLocation = true;
  bool _placingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  // 📍 Load user location
  Future<void> _loadUserLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      if (!mounted) return;

      setState(() {
        _userLocation = LatLng(pos.latitude, pos.longitude);
        _loadingLocation = false;
      });
    } catch (e) {
      setState(() => _loadingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location error: $e")),
      );
    }
  }

  // ✅ CONFIRM ORDER (FIRESTORE)
  Future<void> _confirmOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {
      setState(() => _placingOrder = true);

      final docRef =
          FirebaseFirestore.instance.collection('orders').doc();

      final orderData = {
        "orderId": docRef.id,
        "userId": user.uid,                 // 🔥 IMPORTANT
        "userEmail": user.email,
        "bunkName": widget.bunk['name'],
        "bunkLat": widget.bunk['lat'],
        "bunkLon": widget.bunk['lon'],
        "fuelType": _fuelType,
        "quantity": _quantity.toInt(),
        "price": (_quantity * 100).toInt(),
        "status": "pending",               // tracking starts here
        "userLat": _userLocation!.latitude,
        "userLon": _userLocation!.longitude,
        "createdAt": FieldValue.serverTimestamp(),
      };

      await docRef.set(orderData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order placed successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() => _placingOrder = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Fuel"),
        backgroundColor: Colors.deepOrange,
      ),
      body: _loadingLocation
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ⛽ BUNK INFO
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.local_gas_station,
                          color: Colors.red),
                      title: Text(widget.bunk['name']),
                      subtitle: const Text("Selected petrol bunk"),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🛢 FUEL TYPE
                  const Text(
                    "Fuel Type",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      _fuelButton("Petrol"),
                      const SizedBox(width: 12),
                      _fuelButton("Diesel"),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // 🔢 QUANTITY
                  Text(
                    "Quantity: ${_quantity.toInt()} Liters",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  Slider(
                    min: 1,
                    max: 50,
                    divisions: 49,
                    value: _quantity,
                    label: "${_quantity.toInt()} L",
                    onChanged: (v) => setState(() => _quantity = v),
                  ),

                  const Spacer(),

                  // ✅ CONFIRM BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _placingOrder ? null : _confirmOrder,
                      child: _placingOrder
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Confirm Order",
                              style: TextStyle(fontSize: 18,color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // 🎛 Fuel selection button
  Widget _fuelButton(String type) {
    final selected = _fuelType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _fuelType = type),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.deepOrange : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            type,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
