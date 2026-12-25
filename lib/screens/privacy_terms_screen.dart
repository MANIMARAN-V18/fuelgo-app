import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Privacy Notice & Terms",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Academic Prototype - Student Project Notice",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSection(
              "1. Academic Scope",
              "This application is an educational prototype built solely for academic demonstration and software engineering coursework. No real commercial service exists. No actual fuel is dispatched, transported, or delivered. No real money or bank payments are processed.",
              isDark,
            ),

            _buildSection(
              "2. What Data Is Collected & Stored",
              "We collect only the minimal data necessary for prototype app functionality:\n"
              "• Profile Data: Your name and email address when creating an account.\n"
              "• Order Simulation Data: Simulated fuel type, quantity, timestamps, and order status.\n"
              "• Location Data: Device GPS latitude and longitude used only to locate nearby petrol stations on OpenStreetMap and show simulated delivery routing.",
              isDark,
            ),

            _buildSection(
              "3. How Data Is Stored & Used",
              "All account authentication and order documents are stored in Google Cloud Firestore and Firebase Authentication. Your data is used exclusively to operate this student demo within this session and is never sold, shared, or used for commercial advertising.",
              isDark,
            ),

            _buildSection(
              "4. OpenStreetMap Attribution",
              "Station locations, names, and road geodata are retrieved from OpenStreetMap, Overpass API, and Nominatim under the Open Database License (ODbL). Brand names are displayed solely to describe physical station tags recorded in OpenStreetMap.",
              isDark,
            ),

            _buildSection(
              "5. Account & Data Deletion",
              "You have full control over your data. You can delete your Firebase Authentication account at any time using the 'Delete my account' button in your profile, or email our student project contact at:\n\n"
              "privacy-contact@fuelgo-student-project.edu (placeholder)",
              isDark,
            ),

            _buildSection(
              "6. Emergency Roadside Disclaimer",
              "Do not rely on this application in roadside emergencies. If you are stranded or facing a hazard, immediately dial the national emergency number (112 in India) or call your authorised roadside assistance service.",
              isDark,
            ),

            const SizedBox(height: 24),
            Center(
              child: Text(
                "FuelGo Student Prototype • Version 1.0 (Demo)",
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String body, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}

