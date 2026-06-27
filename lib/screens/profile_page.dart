import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fuel/screens/account.dart';
import 'package:fuel/screens/settings.dart';
import 'package:fuel/screens/signin.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const ProfilePage({super.key, required this.onToggleTheme});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;

  // ---------------------------
  // LOGOUT FUNCTION
  // ---------------------------
  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn.instance.signOut();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              Signin(onToggleTheme: widget.onToggleTheme),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  // ---------------------------
  // LOGOUT CONFIRMATION
  // ---------------------------
  void _promptLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _logout(context);
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // ---------------- PROFILE IMAGE ----------------
            Positioned(
              top: 20,
              left: 20,
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Colors.blueGrey.shade200,
                backgroundImage:
                    const AssetImage("assets/images/profile.jpg"),
              ),
            ),

            // ---------------- MAIN CONTENT ----------------
            Padding(
              padding: const EdgeInsets.only(top: 130),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "Manimaran V",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        user != null
                            ? "User: ${user!.email ?? user!.uid}"
                            : "User not logged in",
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    ProfileCard(
                      icon: Icons.person,
                      title: "Account Details",
                      onTap: () {
                        Get.to(() =>
                            AccountDetailsPage());
                      },
                    ),

                    ProfileCard(
                      icon: Icons.settings,
                      title: "Settings",
                      onTap: () {
                        Get.to(() =>
                            SettingsPage(onToggleTheme: widget.onToggleTheme));
                      },
                    ),

                    ProfileCard(
                      icon: Icons.notifications,
                      title: "Notifications",
                      onTap: () {},
                    ),

                    ProfileCard(
                      icon: Icons.lock,
                      title: "Privacy",
                      onTap: () {},
                    ),

                    ProfileCard(
                      icon: Icons.help_outline,
                      title: "Help & Support",
                      onTap: () {},
                    ),

                    const SizedBox(height: 40),

                    // LOGOUT BUTTON
                    Center(
                      child: ElevatedButton(
                        onPressed: _promptLogout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 40,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          "Logout",
                          style:
                              TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------
// REUSABLE PROFILE CARD
// -----------------------------
class ProfileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.blueGrey),
            const SizedBox(width: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }
}
