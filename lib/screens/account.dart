import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final String userName =
        user?.displayName ?? "User";
    final String userEmail =
        user?.email ?? "Not available";
    final String userPhone =
        user?.phoneNumber ?? "Not added";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Account Details",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ---------------- BASIC INFO ----------------
            _sectionTitle("Basic Information"),
            const SizedBox(height: 12),

            InfoTile(
              icon: Icons.person,
              title: "Full Name",
              value: userName,
            ),
            InfoTile(
              icon: Icons.email,
              title: "Email Address",
              value: userEmail,
            ),
            InfoTile(
              icon: Icons.phone,
              title: "Mobile Number",
              value: userPhone,
            ),

            const SizedBox(height: 24),

            /// ---------------- LOCATION ----------------
            _sectionTitle("Location & Preferences"),
            const SizedBox(height: 12),

            const InfoTile(
              icon: Icons.location_on,
              title: "Default Location",
              value: "Auto-detected (GPS)",
            ),
            const InfoTile(
              icon: Icons.local_gas_station,
              title: "Preferred Fuel",
              value: "Petrol",
            ),

            const SizedBox(height: 24),

            /// ---------------- SECURITY ----------------
            _sectionTitle("Security"),
            const SizedBox(height: 12),

            ActionTile(
              icon: Icons.lock,
              title: "Change Password",
              onTap: () {},
            ),
            ActionTile(
              icon: Icons.verified_user,
              title: "Account Status",
              subtitle: user!.emailVerified ? "Verified" : "Not Verified",
              trailingColor:
                  user.emailVerified ? Colors.green : Colors.red,
              onTap: () {},
            ),

            const SizedBox(height: 24),

            /// ---------------- APP INFO ----------------
            _sectionTitle("Application"),
            const SizedBox(height: 12),

            const InfoTile(
              icon: Icons.info_outline,
              title: "App Version",
              value: "1.0.0",
            ),
            ActionTile(
              icon: Icons.description,
              title: "Terms & Conditions",
              onTap: () {},
            ),
            ActionTile(
              icon: Icons.privacy_tip,
              title: "Privacy Policy",
              onTap: () {},
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// ---------------- INFO TILE ----------------
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.redAccent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- ACTION TILE ----------------
class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? trailingColor;
  final VoidCallback onTap;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        tileColor: Theme.of(context).colorScheme.surface,
        leading: Icon(icon, color: Colors.redAccent),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!, style: GoogleFonts.poppins(fontSize: 12))
            : null,
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: trailingColor ?? Colors.grey,
        ),
      ),
    );
  }
}
