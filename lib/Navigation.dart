import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme_provider.dart';
import 'calendar_page.dart';
import 'contact_page.dart';
import 'Register.dart'; // ✅ IMPORTANT

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // =============================
  // OPEN GOOGLE MAPS LOCATION
  // =============================
  Future<void> _openLocation() async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/place/ACLEDA+Institute+of+Business/@11.6290212,104.8570103,17z",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not open Google Maps';
    }
  }

  // =============================
  // LOGOUT CONFIRMATION DIALOG
  // =============================
  Future<void> _showLogoutDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
  backgroundColor: Colors.white, // ✅ force white
  title: const Text(
    "Logout",
    style: TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.bold,
    ),
  ),
  content: const Text(
    "Are you sure you want to log out?",
    style: TextStyle(
      color: Colors.black54,
    ),
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  actions: [
    TextButton(
      onPressed: () => Navigator.pop(context),
      child: const Text(
        "Cancel",
        style: TextStyle(
          color: Color(0xFFFF6B35),
        ),
      ),
    ),
    ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white, // ✅ force text visible
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      onPressed: () {
        Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
      (_) => false,
    );
        // logout logic
      },
      child: const Text("Logout"),
    ),
  ],
);

      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Drawer(
      child: Column(
        children: [
          // =============================
          // HEADER
          // =============================
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Image.asset(
                    'assets/images/LOGO.png',
                    width: 70,
                  ),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'MOJI FOOD',
                      style: TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Customer',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // =============================
          // MENU + THEME (SCROLLABLE)
          // =============================
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(
                  context,
                  Icons.calendar_today,
                  'Calendar',
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CalendarPage(),
                      ),
                    );
                  },
                ),

                _drawerItem(
                  context,
                  Icons.phone,
                  'Contact',
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ContactPage(),
                      ),
                    );
                  },
                ),

                _drawerItem(
                  context,
                  Icons.location_on,
                  'Location',
                  () async {
                    Navigator.pop(context);
                    await _openLocation();
                  },
                ),

                const Divider(),

                // =============================
                // THEME SECTION
                // =============================
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    "Theme",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  title: const Text("Light"),
                  secondary: const Icon(Icons.light_mode),
                  onChanged: (_) => themeProvider.setLight(),
                ),

                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  title: const Text("Dark"),
                  secondary: const Icon(Icons.dark_mode),
                  onChanged: (_) => themeProvider.setDark(),
                ),

                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  title: const Text("System"),
                  secondary: const Icon(Icons.settings),
                  onChanged: (_) => themeProvider.setSystem(),
                ),
              ],
            ),
          ),

          const Divider(),

          // =============================
          // LOGOUT BUTTON
          // =============================
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: ElevatedButton(
              onPressed: () {
                _showLogoutDialog(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(Icons.logout, color: Colors.white),
                ],
              ),
            ),
          ),

          // =============================
          // APP INFO
          // =============================
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                Text(
                  'App Version: V 1.0.0',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Developed by Team 5',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =============================
  // DRAWER ITEM
  // =============================
  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).iconTheme.color),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onTap,
    );
  }
}
