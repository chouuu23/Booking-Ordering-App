import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'Food.dart';
import 'Search.dart';
import 'home_screen.dart';
import 'user_session.dart';
import 'Register.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // CHANGE PROFILE IMAGE
  Future<void> _changeProfilePicture() async {
    final picker = ImagePicker();
    final XFile? pickedImg =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedImg == null) return;

    Uint8List bytes = await pickedImg.readAsBytes();

    setState(() {
      UserSession.profileImageBytes = bytes;
    });
  }

  // LOGOUT ALERT
  Future<void> _logoutUser() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Log Out"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context, false),
            ),
            TextButton(
              child: const Text("Log Out"),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );

    if (confirm) {
      UserSession.logout();

      // Success SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Logged out successfully"),
          duration: Duration(seconds: 2),
        ),
      );

      // Go to REGISTER screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RegisterPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = UserSession.userName ?? "Guest";
    final email = UserSession.userEmail ?? "No Email";

    return Scaffold(
      backgroundColor: const Color(0xFFFFA46C),
      bottomNavigationBar: bottomNav(context),

      body: SafeArea(
        child: Column(
          children: [
            // Back Button
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // White rounded header section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 40, bottom: 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(40)),
                      ),
                      child: Column(
                        children: [
                          // Profile Avatar + Edit Button
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 55,
                                backgroundColor: Colors.grey[300],
                                backgroundImage:
                                    UserSession.profileImageBytes != null
                                        ? MemoryImage(
                                            UserSession.profileImageBytes!)
                                        : null,
                                child: UserSession.profileImageBytes == null
                                    ? const Icon(Icons.person,
                                        size: 60, color: Colors.white)
                                    : null,
                              ),

                              GestureDetector(
                                onTap: _changeProfilePicture,
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.orange,
                                  child: const Icon(Icons.edit,
                                      color: Colors.white, size: 18),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // User Name
                          Text(
                            name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold),
                          ),

                          // Email
                          Text(
                            email,
                            style: const TextStyle(
                                fontSize: 16, color: Colors.black54),
                          ),

                          const SizedBox(height: 30),

                          // Menu Cards
                          menuCard(
                            icon: Icons.credit_card,
                            title: "Payment Detail",
                            onTap: () {},
                          ),

                          menuCard(
                            icon: Icons.receipt_long,
                            title: "Order History",
                            onTap: () {},
                          ),

                          const SizedBox(height: 30),

                          // Logout Button
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 25),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _logoutUser,
                              icon: const Icon(Icons.logout),
                              label: const Text(
                                "Log Out",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Menu Card Widget
  Widget menuCard(
      {required IconData icon,
      required String title,
      required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3))
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.orange.shade100,
                    child: Icon(icon, color: Colors.orange),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w500)),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.black54),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // Bottom Navigation Bar
  Widget bottomNav(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Color(0xFFFFA56C),
        borderRadius:
            BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          navButton(context, Icons.home, "Home", false, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }),
          navButton(context, Icons.fastfood, "Food", false, () {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => const FoodPage()));
          }),
          navButton(context, Icons.search, "Search", false, () {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SearchPage()));
          }),
          navButton(context, Icons.person, "Account", true, () {}),
        ],
      ),
    );
  }

  Widget navButton(
      BuildContext context, IconData icon, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: active ? Colors.white : Colors.black54),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: active ? Colors.white : Colors.black54)),
        ],
      ),
    );
  }
}
