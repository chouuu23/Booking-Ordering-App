// lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFFFFE8E0),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Image.asset('assets/images/LOGO.png', width: 70),
                ),
                const SizedBox(width: 15),
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MOJI FOOD', style: TextStyle(color: Color(0xFFFF6B35), fontSize: 26, fontWeight: FontWeight.w900)),
                    Text('Customer', style: TextStyle(color: Colors.black54, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),

          // Menu Items
          _drawerItem(Icons.person_add, 'For enrollment'),
          _drawerItem(Icons.manage_accounts, 'Manage enrollment'),
          _drawerItem(Icons.event, 'Events'),
          _drawerItem(Icons.calendar_today, 'Calendar'),
          _drawerItem(Icons.phone, 'Contact'),
          _drawerItem(Icons.location_city, 'Campus'),
          _drawerItem(Icons.assignment, 'Apply'),
          _drawerItem(Icons.location_on, 'Location'),
          _drawerItem(Icons.question_answer, 'FAQ'),
          _drawerItem(Icons.link, 'Link Tree'),
          const Divider(),

          // Logout Button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
                Navigator.pushReplacementNamed(context, '/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Logout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(width: 10),
                  Icon(Icons.logout, color: Colors.white),
                ],
              ),
            ),
          ),

          // App Version
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text('App Version: V 1.0.0', style: TextStyle(color: Colors.black54)),
                Text('Develop by Team AUB', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: () {
        // Add navigation later
      },
    );
  }
}