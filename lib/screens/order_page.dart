import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fuel/screens/tracking_page.dart';
import 'package:fuel/utils/order_pricing.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class FuelOrderPage extends StatefulWidget {
  final Map<String, dynamic> bunk;

  const FuelOrderPage({super.key, required this.bunk});

  @override
  State<FuelOrderPage> createState() => _FuelOrderPageState();
}

class _FuelOrderPageState extends State<FuelOrderPage> {
  String _fuelType = "Petrol";
  double _quantity = 10;
  String _deliverySpeed = "Express";
  String _paymentMethod = "UPI";

  final Map<String, int> _fuelPrices = {
    "Petrol": 100,
    "Diesel": 92,
    "CNG": 85,
    "Premium": 108,
  };
  int _deliveryFeeStandard = 30;
  int _deliveryFeeExpress = 60;
  int _safetySealFee = 15;

  LatLng? _userLocation;
  bool _loadingLocation = true;
  bool _placingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
    _loadFuelRates();
  }

  Future<void> _loadFuelRates() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('config').doc('fuelRates').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        if (!mounted) return;
        setState(() {
          if (data['Petrol'] != null) _fuelPrices['Petrol'] = (data['Petrol'] as num).toInt();
          if (data['Diesel'] != null) _fuelPrices['Diesel'] = (data['Diesel'] as num).toInt();
          if (data['CNG'] != null) _fuelPrices['CNG'] = (data['CNG'] as num).toInt();
          if (data['Premium'] != null) _fuelPrices['Premium'] = (data['Premium'] as num).toInt();
          if (data['deliveryFeeStandard'] != null) _deliveryFeeStandard = (data['deliveryFeeStandard'] as num).toInt();
          if (data['deliveryFeeExpress'] != null) _deliveryFeeExpress = (data['deliveryFeeExpress'] as num).toInt();
          if (data['safetySealFee'] != null) _safetySealFee = (data['safetySealFee'] as num).toInt();
        });
      }
    } catch (_) {
      // Keep safe defaults if config read fails
    }
  }

  Future<void> _loadUserLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;

      setState(() {
        _userLocation = LatLng(pos.latitude, pos.longitude);
        _loadingLocation = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _userLocation = const LatLng(13.0827, 80.2707); // Fallback coordinate
        _loadingLocation = false;
      });
    }
  }

  int get _baseFuelPrice => _fuelPrices[_fuelType] ?? 100;
  int get _fuelTotal => _baseFuelPrice * _quantity.toInt();
  int get _deliveryFee => _deliverySpeed == "Express" ? _deliveryFeeExpress : _deliveryFeeStandard;
  int get _grandTotal => calculateOrderTotal(
        pricePerLitre: _baseFuelPrice,
        quantity: _quantity.toInt(),
        deliverySpeed: _deliverySpeed,
        deliveryFeeStandard: _deliveryFeeStandard,
        deliveryFeeExpress: _deliveryFeeExpress,
        safetySealFee: _safetySealFee,
      );

  Future<void> _confirmOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please sign in to place your order")),
      );
      return;
    }

    try {
      setState(() => _placingOrder = true);

      final docRef = FirebaseFirestore.instance.collection('orders').doc();
      final secretRef = docRef.collection('private').doc('secret');
      final generatedOtp = (100000 + math.Random().nextInt(900000)).toString();

      final orderData = {
        "orderId": docRef.id,
        "userId": user.uid,
        "userEmail": user.email ?? "customer@fuelgo.com",
        "userName": user.displayName ?? "Customer",
        "bunkName": widget.bunk['name'] ?? "Nearby Petrol Station (from OpenStreetMap)",
        "bunkLat": widget.bunk['lat'] ?? 13.0827,
        "bunkLon": widget.bunk['lon'] ?? 80.2707,
        "fuelType": _fuelType,
        "quantity": _quantity.toInt(),
        "pricePerLitre": _baseFuelPrice,
        "price": _grandTotal,
        "deliverySpeed": _deliverySpeed,
        "paymentMethod": _paymentMethod,
        "status": "pending",
        "driverId": null,
        "driverName": null,
        "driverPhone": null,
        "driverPlate": null,
        "userLat": _userLocation?.latitude ?? 13.0827,
        "userLon": _userLocation?.longitude ?? 80.2707,
        "createdAt": FieldValue.serverTimestamp(),
      };

      final batch = FirebaseFirestore.instance.batch();
      batch.set(docRef, orderData);
      batch.set(secretRef, {
        "otp": generatedOtp,
        "createdAt": FieldValue.serverTimestamp(),
      });
      await batch.commit();

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 50),
              ),
              const SizedBox(height: 16),
              Text(
                "Demo Order Placed!",
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "This is an academic simulation. No real fuel will be delivered and no money was charged.\n\nYour Secret OTP: $generatedOtp",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingPage(orderId: docRef.id),
                      ),
                    );
                  },
                  child: const Text("Track Demo Dispatch"),
                ),
              ),
            ],
          ),
        ),
      );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Fuel Checkout",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      ),
      body: _loadingLocation
          ? const Center(child: CircularProgressIndicator(color: Colors.deepOrange))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ⛽ SELECTED STATION CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_gas_station_rounded,
                            color: Colors.deepOrange,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.bunk['name'] ?? "Partner Fuel Station",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.my_location, size: 14, color: Colors.blue),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Delivery to Live GPS",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 🛢 SELECT FUEL TYPE
                  _sectionHeader("1. Select Fuel Type (Sample price - demo)"),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _fuelPrices.keys.map((type) {
                      final isSelected = _fuelType == type;
                      return GestureDetector(
                        onTap: () => setState(() => _fuelType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.deepOrange
                                : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                type,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "₹${_fuelPrices[type]}/L (demo)",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected ? Colors.white70 : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // 🔢 QUANTITY SELECTOR
                  _sectionHeader("2. Fuel Quantity"),
                  const SizedBox(height: 8),

                  // Quick presets
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [5.0, 10.0, 20.0, 35.0, 50.0].map((preset) {
                      final isSelected = _quantity == preset;
                      return GestureDetector(
                        onTap: () => setState(() => _quantity = preset),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.deepOrange.withValues(alpha: 0.15)
                                : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            "${preset.toInt()}L",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.deepOrange : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),

                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.deepOrange,
                      thumbColor: Colors.deepOrange,
                      overlayColor: Colors.deepOrange.withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      min: 2,
                      max: 50,
                      divisions: 48,
                      value: _quantity,
                      label: "${_quantity.toInt()} Liters",
                      onChanged: (v) => setState(() => _quantity = v),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ⚡ DELIVERY SPEED
                  _sectionHeader("3. Delivery Speed"),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _speedCard(
                          title: "Express (demo)",
                          subtitle: "Estimated time (demo)",
                          icon: Icons.bolt_rounded,
                          speed: "Express",
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _speedCard(
                          title: "Standard (demo)",
                          subtitle: "Estimated time (demo)",
                          icon: Icons.access_time_rounded,
                          speed: "Standard",
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 💳 PAYMENT METHOD
                  _sectionHeader("4. Payment Option"),
                  const SizedBox(height: 6),
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, size: 14, color: Colors.amber),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Simulated payment - no money is charged",
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: ["UPI", "Card", "Cash"].map((method) {
                      final isSelected = _paymentMethod == method;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _paymentMethod = method),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.deepOrange.withValues(alpha: 0.15)
                                  : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                method == "UPI" ? "UPI / GPay" : method,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.deepOrange : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // 🧾 PRICE SUMMARY
                  _sectionHeader("Bill Summary"),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _billRow("Fuel (${_quantity.toInt()}L x ₹$_baseFuelPrice)", "₹$_fuelTotal"),
                        const SizedBox(height: 6),
                        _billRow("Delivery Fee", "₹$_deliveryFee"),
                        const SizedBox(height: 6),
                        _billRow("Safety Seal & Handling", "₹$_safetySealFee"),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Payable",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              "₹$_grandTotal",
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: Colors.deepOrange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _placingOrder ? null : _confirmOrder,
              child: _placingOrder
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flash_on_rounded, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          "Confirm Demo Order • Simulated (₹${_grandTotal.round()})",
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold),
    );
  }

  Widget _speedCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String speed,
    required bool isDark,
  }) {
    final isSelected = _deliverySpeed == speed;

    return GestureDetector(
      onTap: () => setState(() => _deliverySpeed = speed),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.deepOrange.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.deepOrange : Colors.grey, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? Colors.deepOrange : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _billRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
