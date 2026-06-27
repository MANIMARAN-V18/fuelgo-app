import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const SettingsPage({super.key, required this.onToggleTheme});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Profile Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: _boxDecoration(),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "User Name",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "user@email.com",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            _sectionTitle("App Settings"),

            _settingTile(
              icon: Icons.dark_mode,
              title: "Dark Mode",
              trailing: Switch(
                value: isDark,
                onChanged: (_) => widget.onToggleTheme(),
              ),
            ),

            _settingTile(
              icon: Icons.notifications,
              title: "Notifications",
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),

            _settingTile(
              icon: Icons.lock,
              title: "Privacy & Security",
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),

            _sectionTitle("Support"),

            _settingTile(
              icon: Icons.help_outline,
              title: "Help Center",
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),

            _settingTile(
              icon: Icons.info_outline,
              title: "About App",
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),

           

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------- UI Components ----------
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.redAccent),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          color: textColor,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,

      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
        ),
      ],
    );
  }
}
