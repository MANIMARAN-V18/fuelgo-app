import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Live Delivery Tracking",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error tracking order"));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'pending';
          final fuelType = data['fuelType'] ?? 'Petrol';
          final quantity = data['quantity'] ?? 5;
          final price = data['price'] ?? 500;
          final bunkName = data['bunkName'] ?? 'Verified Petrol Station';

          if (status == "cancelled") {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cancel_outlined, color: Colors.red, size: 70),
                    const SizedBox(height: 16),
                    Text(
                      "Order Cancelled",
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "This fuel delivery request was cancelled.",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Go Back"),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🕒 LIVE ETA CARD
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE65C00), Color(0xFFF9D423)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepOrange.withValues(alpha: 0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            color: Colors.deepOrange,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status == "delivered" ? "Delivered 🎉" : "Estimated Arrival",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              status == "delivered"
                                  ? "Fuel Tank Refilled"
                                  : (status == "out_for_delivery" ? "8 - 12 mins" : "15 - 20 mins"),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Bowser en-route to your GPS location",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 🔐 DELIVERY OTP CODE (REALTIME FROM FIRESTORE)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.deepOrange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shield_rounded, color: Colors.deepOrange, size: 22),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Delivery Verification OTP",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                "Share with pilot before refuelling",
                                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ],
                      ),
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('orders')
                            .doc(widget.orderId)
                            .collection('private')
                            .doc('secret')
                            .snapshots(),
                        builder: (context, secretSnap) {
                          String otpText = "••••••";
                          if (secretSnap.hasData && secretSnap.data!.exists) {
                            final secretData = secretSnap.data!.data() as Map<String, dynamic>?;
                            if (secretData != null && secretData['otp'] != null) {
                              otpText = secretData['otp'].toString();
                            }
                          }
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              otpText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2.5,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 👨‍✈️ DELIVERY PARTNER CARD (REALTIME FROM FIRESTORE)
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
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: data['driverName'] != null
                            ? Colors.deepOrange
                            : Colors.grey.withValues(alpha: 0.3),
                        child: Icon(
                          Icons.person,
                          color: data['driverName'] != null ? Colors.white : Colors.grey,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['driverName'] ?? "Assigning Nearest Fuel Pilot...",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (data['driverName'] != null) ...[
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                  const Text(" 4.9 ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text("• Bowser ${data['driverPlate'] ?? 'TN 01 AB 8842'}", style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                                ] else ...[
                                  Text(
                                    "GPS auto-match in progress",
                                    style: TextStyle(fontSize: 11, color: Colors.orange[700], fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (data['driverName'] != null)
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.green.withValues(alpha: 0.15),
                          ),
                          icon: const Icon(Icons.call, color: Colors.green),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Calling ${data['driverName']}...")),
                            );
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 🚚 PROGRESS TIMELINE
                Text(
                  "Order Milestones",
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _timelineStep("Order Confirmed", "Fuel request received & logged", status, "pending"),
                      _timelineDivider(status, "station_accepted"),
                      _timelineStep("Station Accepted", "Partner station confirmed order", status, "station_accepted"),
                      _timelineDivider(status, "driver_assigned"),
                      _timelineStep("Driver Assigned", "Delivery pilot assigned to order", status, "driver_assigned"),
                      _timelineDivider(status, "fuel_dispensed"),
                      _timelineStep("Fuel Dispensed", "Fuel loaded & safety sealed at station", status, "fuel_dispensed"),
                      _timelineDivider(status, "out_for_delivery"),
                      _timelineStep("Out for Delivery", "Pilot en-route to your exact pin", status, "out_for_delivery"),
                      _timelineDivider(status, "delivered"),
                      _timelineStep("Tank Filled & Delivered", "Safe contactless transaction completed", status, "delivered"),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 🧾 ORDER SUMMARY
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(bunkName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text("$fuelType • $quantity Liters", style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                        ],
                      ),
                      Text(
                        "₹$price",
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.deepOrange),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _timelineStep(String title, String subtitle, String currentStatus, String stepStatus) {
    final isCompleted = _statusIndex(currentStatus) >= _statusIndex(stepStatus);
    final isCurrent = currentStatus == stepStatus;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.3),
            border: isCurrent ? Border.all(color: Colors.deepOrange, width: 3) : null,
          ),
          child: Icon(
            isCompleted ? Icons.check : Icons.circle,
            size: 14,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                  color: isCompleted ? null : Colors.grey,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timelineDivider(String currentStatus, String nextStatus) {
    final isCompleted = _statusIndex(currentStatus) >= _statusIndex(nextStatus);

    return Container(
      margin: const EdgeInsets.only(left: 13),
      height: 26,
      width: 2,
      color: isCompleted ? Colors.deepOrange : Colors.grey.withValues(alpha: 0.2),
    );
  }

  int _statusIndex(String status) {
    switch (status) {
      case "pending":
        return 1;
      case "station_accepted":
      case "accepted":
        return 2;
      case "driver_assigned":
      case "arrived_at_station":
        return 3;
      case "fuel_dispensed":
        return 4;
      case "out_for_delivery":
      case "arrived_at_customer":
        return 5;
      case "delivered":
        return 6;
      default:
        return 0;
    }
  }
}
