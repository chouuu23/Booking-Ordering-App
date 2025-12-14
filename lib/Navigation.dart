// lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'calendar_page.dart';
import 'contact_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // =============================
  // OPEN GOOGLE MAPS LOCATION
  // =============================
  Future<void> _openLocation() async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/place/ACLEDA+Institute+of+Business/@11.6290212,104.8570103,17z",
    );

    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Could not open Google Maps';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // =============================
          // HEADER
          // =============================
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFFFFE8E0),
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
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MOJI FOOD',
                      style: TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Customer',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // =============================
          // MENU ITEMS
          // =============================
          _drawerItem(
            context,
            Icons.calendar_today,
            'Calendar',
            () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarPage()),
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
                MaterialPageRoute(builder: (_) => const ContactPage()),
              );
            },
          ),

          // ✅ LOCATION → GOOGLE MAPS
          _drawerItem(
            context,
            Icons.location_on,
            'Location',
            () async {
              Navigator.pop(context);
              await _openLocation();
            },
          ),

          _drawerItem(
            context,
            Icons.question_answer,
            'FAQ',
            () {
              Navigator.pop(context);
            },
          ),

          _drawerItem(
            context,
            Icons.link,
            'Link Tree',
            () {
              Navigator.pop(context);
            },
          ),

          const Divider(),

          // =============================
          // LOGOUT
          // =============================
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
                Navigator.pushReplacementNamed(context, '/login');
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
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'App Version: V 1.0.0',
                  style: TextStyle(color: Colors.black54),
                ),
                Text(
                  'Developed by Team 5',
                  style: TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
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
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: onTap,
    );
  }
}
