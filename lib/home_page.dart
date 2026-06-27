import 'package:flutter/material.dart';
import 'package:fuel/screens/nearby.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ---------------- BANNER ----------------
          Container(
            margin: const EdgeInsets.all(20),
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: const DecorationImage(
                image: AssetImage('assets/images/fuel_banner.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Emergency Fuel Delivery",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Fuel delivered wherever you are",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          /// ---------------- REQUEST BUTTON ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const NearbyBunksBottomSheet(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.local_gas_station, color: Colors.white),
              label: const Text(
                "Request Fuel Now",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),

          const SizedBox(height: 30),

          _sectionTitle("Our Services"),

          /// ---------------- SERVICES GRID ----------------
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: const [
              ServiceCard(
                icon: Icons.local_gas_station,
                title: "Fuel Delivery",
              ),
              ServiceCard(icon: Icons.location_on, title: "Nearby Bunks"),
              ServiceCard(icon: Icons.car_repair, title: "Vehicle Help"),
              ServiceCard(icon: Icons.support_agent, title: "24/7 Support"),
            ],
          ),

          const SizedBox(height: 24),

          _sectionTitle("Nearby Petrol Bunks"),

          const SizedBox(height: 12),

          /// ---------------- BUNK LIST ----------------
          SizedBox(
            height: 170,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                BunkCard(
                  name: "IndianOil",
                  distance: "2.3 km",
                  status: "Open 24 hrs",
                ),
                BunkCard(
                  name: "HP Petrol",
                  distance: "3.1 km",
                  status: "Closes at 11 PM",
                ),
                BunkCard(
                  name: "Shell",
                  distance: "4.2 km",
                  status: "Open 24 hrs",
                ),
                BunkCard(
                  name: "BPCL",
                  distance: "5.0 km",
                  status: "Open 24 hrs",
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          /// ---------------- HOW IT WORKS ----------------
          _sectionTitle("How It Works"),

          const SizedBox(height: 16),

          const _StepTile(
            icon: Icons.my_location,
            title: "Share Location",
            subtitle: "We auto-detect your current location",
          ),
          const _StepTile(
            icon: Icons.local_gas_station,
            title: "Choose Fuel",
            subtitle: "Select fuel type & quantity",
          ),
          const _StepTile(
            icon: Icons.delivery_dining,
            title: "Track Delivery",
            subtitle: "Live tracking until delivered",
          ),

          const SizedBox(height: 32),

          /// ---------------- WHY CHOOSE US ----------------
          _sectionTitle("Why Choose Us"),

          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: const [
              WhyCard(
                icon: Icons.flash_on,
                title: "Fast Delivery",
                subtitle: "Emergency fuel delivered in minutes",
              ),
              WhyCard(
                icon: Icons.location_searching,
                title: "Smart GPS System",
                subtitle: "Nearest bunk selected automatically",
              ),
              WhyCard(
                icon: Icons.verified_user,
                title: "Verified Partners",
                subtitle: "Trusted & certified fuel providers",
              ),
              WhyCard(
                icon: Icons.security,
                title: "Safe Handling",
                subtitle: "Government-approved safety standards",
              ),
            ],
          ),

          const SizedBox(height: 32),

          /// ---------------- SAFETY ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "100% safe & government-approved fuel handling",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// SECTION TITLE
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// ---------------- SERVICE CARD ----------------
class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const ServiceCard({required this.icon, required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.redAccent, size: 36),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// ---------------- BUNK CARD ----------------
class BunkCard extends StatelessWidget {
  final String name;
  final String distance;
  final String status;

  const BunkCard({
    required this.name,
    required this.distance,
    required this.status,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOpen = status.toLowerCase().contains('open');

    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.local_gas_station,
            color: Colors.redAccent,
            size: 36,
          ),
          const SizedBox(height: 8),
          Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(distance, style: GoogleFonts.poppins(color: Colors.redAccent)),
          const Spacer(),
          Row(
            children: [
              CircleAvatar(
                radius: 6,
                backgroundColor: isOpen ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(status, style: GoogleFonts.poppins(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

/// ---------------- STEP TILE ----------------
class _StepTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _StepTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.redAccent.withOpacity(0.1),
        child: Icon(icon, color: Colors.redAccent),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12)),
    );
  }
}

/// ---------------- FEATURE TILE ----------------
// ignore: unused_element
class _FeatureTile extends StatelessWidget {
  final String text;

  const _FeatureTile({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- WHY CHOOSE US CARD ----------------
class WhyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const WhyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.redAccent.withOpacity(0.12),
            child: Icon(icon, color: Colors.redAccent),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
