// lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:aub_splash_screen/Navigation.dart';
import 'calendar_page.dart';// <-- ADD THIS IMPORT
import 'contact_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // =============================
          // DRAWER HEADER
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
              Navigator.pop(context); // close drawer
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
              // TODO: Navigate to ContactPage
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
            () {
              Navigator.pop(context);
              // TODO: Navigate to LocationPage
            },
          ),

          _drawerItem(
            context,
            Icons.question_answer,
            'FAQ',
            () {
              Navigator.pop(context);
              // TODO: Navigate to FAQPage
            },
          ),

          _drawerItem(
            context,
            Icons.link,
            'Link Tree',
            () {
              Navigator.pop(context);
              // TODO: Navigate to LinkTreePage
            },
          ),

          const Divider(),

          // =============================
          // LOGOUT BUTTON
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
                  'Develop by Team 5',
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
  // DRAWER ITEM WIDGET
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
