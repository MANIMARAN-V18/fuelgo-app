import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderTrackingPage extends StatelessWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Tracking"),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {

          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          // ❌ No order
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'pending';

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🧾 ORDER DETAILS
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(data['bunkName'] ?? "Petrol Bunk"),
                    subtitle: Text(
                      "${data['fuelType']} • ${data['quantity']} L",
                    ),
                    trailing: Text(
                      "₹${data['price']}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ❌ CANCELLED MESSAGE
                if (status == "cancelled") ...[
                  Center(
                    child: Column(
                      children: const [
                        Icon(Icons.cancel, color: Colors.red, size: 60),
                        SizedBox(height: 12),
                        Text(
                          "Order Cancelled",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[

                  // 🚚 ORDER STATUS STEPS
                  _buildStep("Order Placed", status, "pending"),
                  _buildStep("Order Accepted", status, "accepted"),
                  _buildStep("Out for Delivery", status, "out_for_delivery"),
                  _buildStep("Delivered", status, "delivered"),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(String title, String currentStatus, String stepStatus) {
    final isCompleted =
        _statusIndex(currentStatus) >= _statusIndex(stepStatus);

    return ListTile(
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: isCompleted ? Colors.green : Colors.grey,
        child: Icon(
          isCompleted ? Icons.check : Icons.circle,
          size: 16,
          color: Colors.white,
        ),
      ),
      title: Text(title),
    );
  }

  int _statusIndex(String status) {
    switch (status) {
      case "pending":
        return 1;
      case "accepted":
        return 2;
      case "out_for_delivery":
        return 3;
      case "delivered":
        return 4;
      case "cancelled":
        return 0; // 🔥 important
      default:
        return 0;
    }
  }
}
