import 'package:flutter/material.dart';
import 'package:fuel/screens/nearby.dart';
import 'package:fuel/screens/order_page.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onNavigateToMap;

  const HomePage({super.key, required this.onNavigateToMap});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  String _selectedCity = "Chennai";
  final List<String> _cities = ["Chennai", "Mumbai", "Delhi", "Bengaluru", "Hyderabad"];

  final Map<String, Map<String, double>> _cityFuelPrices = {
    "Chennai": {"Petrol": 100.85, "Diesel": 92.43, "CNG": 84.50, "XP95": 108.20},
    "Mumbai": {"Petrol": 104.21, "Diesel": 92.15, "CNG": 76.00, "XP95": 111.40},
    "Delhi": {"Petrol": 94.72, "Diesel": 87.62, "CNG": 75.09, "XP95": 102.10},
    "Bengaluru": {"Petrol": 102.86, "Diesel": 88.94, "CNG": 82.50, "XP95": 109.80},
    "Hyderabad": {"Petrol": 109.66, "Diesel": 97.82, "CNG": 90.00, "XP95": 116.50},
  };

  int _selectedVehicleIndex = 0;
  final List<Map<String, dynamic>> _vehicles = [
    {"type": "Car / SUV", "icon": Icons.directions_car_rounded, "fuel": "Petrol / Diesel"},
    {"type": "Motorcycle", "icon": Icons.two_wheeler_rounded, "fuel": "Petrol"},
    {"type": "Van / Cab", "icon": Icons.airport_shuttle_rounded, "fuel": "Diesel / CNG"},
    {"type": "Commercial", "icon": Icons.local_shipping_rounded, "fuel": "Diesel"},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning ☀️";
    if (hour < 17) return "Good Afternoon 🌤️";
    return "Good Evening 🌙";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------------- USER GREETING & STATUS ----------------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Fuel on-demand • Estimated time (demo)",
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: Colors.green),
                      SizedBox(width: 6),
                      Text(
                        "Demo Dispatch",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------------- HERO BANNER WITH EMERGENCY SOS ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F1C2C), Color(0xFF928DAB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "⚡ DEMO PROTOTYPE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.ev_station_rounded,
                        color: Colors.white70,
                        size: 26,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Academic Fuel Prototype",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "For real emergencies, call your roadside assistance or local emergency number (112 in India). This demo cannot send fuel.",
                        style: GoogleFonts.poppins(
                          color: Colors.amberAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: SizedBox(
                      width: double.infinity,
                      height: 44,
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
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.flash_on_rounded, size: 20),
                        label: const Text(
                          "Explore Nearby Stations (OSM Demo)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ---------------- VEHICLE SELECTOR ----------------
          _sectionTitle("Select Your Vehicle", isDark),
          const SizedBox(height: 10),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _vehicles.length,
              itemBuilder: (context, index) {
                final v = _vehicles[index];
                final isSelected = _selectedVehicleIndex == index;

                return GestureDetector(
                  onTap: () => setState(() => _selectedVehicleIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 140,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.deepOrange
                          : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? Colors.deepOrange
                            : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isSelected ? Colors.deepOrange : Colors.black)
                              .withValues(alpha: isSelected ? 0.25 : 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          v["icon"] as IconData,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.orangeAccent : Colors.deepOrange),
                          size: 26,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                v["type"] as String,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark ? Colors.white : Colors.black87),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                v["fuel"] as String,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isSelected
                                      ? Colors.white70
                                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ---------------- DAILY FUEL PRICE TICKER ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _sectionTitle("Fuel Rates - Sample price (demo)", isDark, padding: EdgeInsets.zero),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedCity,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.deepOrange),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  dropdownColor: isDark ? const Color(0xFF222222) : Colors.white,
                  items: _cities.map((city) {
                    return DropdownMenuItem(
                      value: city,
                      child: Text(city),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCity = val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildFuelPricesWidget(isDark),

          const SizedBox(height: 24),

          // ---------------- SERVICES GRID ----------------
          _sectionTitle("Quick Services", isDark),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.35,
            children: [
              _ServiceTile(
                icon: Icons.local_gas_station_rounded,
                title: "Fuel Delivery",
                subtitle: "Petrol & Diesel",
                gradient: const [Color(0xFFFF512F), Color(0xFFDD2476)],
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const NearbyBunksBottomSheet(),
                  );
                },
              ),
              _ServiceTile(
                icon: Icons.map_rounded,
                title: "Live Map",
                subtitle: "Find Nearby (OSM)",
                gradient: const [Color(0xFF2193b0), Color(0xFF6dd5ed)],
                onTap: widget.onNavigateToMap,
              ),
              _ServiceTile(
                icon: Icons.battery_charging_full_rounded,
                title: "EV Assistance",
                subtitle: "Mobile Charging",
                gradient: const [Color(0xFF11998e), Color(0xFF38ef7d)],
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Mobile EV Quick Charging dispatched nearby!")),
                  );
                },
              ),
              _ServiceTile(
                icon: Icons.support_agent_rounded,
                title: "Roadside SOS",
                subtitle: "24/7 Helpline",
                gradient: const [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Connecting to 24/7 Roadside Assistance...")),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ---------------- NEARBY PETROL BUNKS HORIZONTAL CARDS ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _sectionTitle("Nearby Stations (from OpenStreetMap)", isDark, padding: EdgeInsets.zero),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: widget.onNavigateToMap,
                  child: const Text(
                    "View on Map >",
                    style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          SizedBox(
            height: 185,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              children: [
                _InteractiveBunkCard(
                  name: "IndianOil Station",
                  brand: "IndianOil",
                  distance: "1.8 km",
                  eta: "12 min",
                  rating: "4.8",
                  lat: 13.0827,
                  lon: 80.2707,
                  isDark: isDark,
                ),
                _InteractiveBunkCard(
                  name: "HP Auto Care",
                  brand: "HP",
                  distance: "2.5 km",
                  eta: "16 min",
                  rating: "4.7",
                  lat: 13.0850,
                  lon: 80.2750,
                  isDark: isDark,
                ),
                _InteractiveBunkCard(
                  name: "Bharat Petroleum",
                  brand: "Bharat Petroleum",
                  distance: "3.2 km",
                  eta: "20 min",
                  rating: "4.9",
                  lat: 13.0900,
                  lon: 80.2600,
                  isDark: isDark,
                ),
                _InteractiveBunkCard(
                  name: "Shell Fuel Point",
                  brand: "Shell",
                  distance: "4.1 km",
                  eta: "25 min",
                  rating: "4.9",
                  lat: 13.0780,
                  lon: 80.2500,
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              "Brand names are shown only to describe stations found on OpenStreetMap",
              style: TextStyle(
                fontSize: 10.5,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ---------------- SAFETY & GUARANTEE BADGE ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.amber.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.amber,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Academic Prototype Demonstration",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "This is a student project demonstration. Not affiliated with PESO or oil marketing companies.",
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 90), // Space for floating bottom nav
        ],
      ),
    );
  }

  Widget _buildFuelPricesWidget(bool isDark) {
    final prices = _cityFuelPrices[_selectedCity] ?? _cityFuelPrices["Chennai"]!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _PriceItem(label: "Petrol", price: "₹${prices['Petrol']}", isDark: isDark, change: "+0.12"),
            _divider(isDark),
            _PriceItem(label: "Diesel", price: "₹${prices['Diesel']}", isDark: isDark, change: "-0.05"),
            _divider(isDark),
            _PriceItem(label: "CNG", price: "₹${prices['CNG']}", isDark: isDark, change: "0.00"),
            _divider(isDark),
            _PriceItem(label: "XP95", price: "₹${prices['XP95']}", isDark: isDark, change: "+0.15"),
          ],
        ),
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Container(
      height: 36,
      width: 1,
      color: isDark ? Colors.white12 : Colors.black12,
    );
  }

  Widget _sectionTitle(String title, bool isDark, {EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 20)}) {
    return Padding(
      padding: padding,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}

// ---------------- PRICE ITEM ----------------
class _PriceItem extends StatelessWidget {
  final String label;
  final String price;
  final String change;
  final bool isDark;

  const _PriceItem({
    required this.label,
    required this.price,
    required this.change,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = change.startsWith("+");
    final isDown = change.startsWith("-");

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          price,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.deepOrange,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUp ? Icons.arrow_drop_up : (isDown ? Icons.arrow_drop_down : Icons.remove),
              size: 14,
              color: isUp ? Colors.red : (isDown ? Colors.green : Colors.grey),
            ),
            Text(
              change,
              style: TextStyle(
                fontSize: 10,
                color: isUp ? Colors.red : (isDown ? Colors.green : Colors.grey),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------- SERVICE TILE ----------------
class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- INTERACTIVE BUNK CARD ----------------
class _InteractiveBunkCard extends StatelessWidget {
  final String name;
  final String brand;
  final String distance;
  final String eta;
  final String rating;
  final double lat;
  final double lon;
  final bool isDark;

  const _InteractiveBunkCard({
    required this.name,
    required this.brand,
    required this.distance,
    required this.eta,
    required this.rating,
    required this.lat,
    required this.lon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_gas_station_rounded,
                  color: Colors.deepOrange,
                  size: 22,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 2),
                  Text(
                    rating,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                "$distance • $eta ETA",
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FuelOrderPage(
                      bunk: {
                        "name": name,
                        "lat": lat,
                        "lon": lon,
                        "brand": brand,
                      },
                    ),
                  ),
                );
              },
              child: const Text(
                "Order Now",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
