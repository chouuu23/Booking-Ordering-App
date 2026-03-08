import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import 'auth_provider.dart';
import 'user_session.dart';

import 'payment_history_list_page.dart';
import 'reservation_list_page.dart';
import 'home_screen.dart';
import 'Food.dart';
import 'Search.dart';
import 'setting_page.dart';
import 'Register.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Uint8List? localAvatar;
  bool uploading = false;

  // ================= UPLOAD AVATAR =================
  Future<void> _changeProfilePicture() async {
    final picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);

    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final auth = context.read<AuthProvider>();

    if (UserSession.token == null) return;

    setState(() {
      uploading = true;
      localAvatar = bytes; // instant preview
    });

    try {
      final uri = Uri.parse(
        "https://lychou19.pythonanywhere.com/api/profile/avatar/",
      );

      final request = http.MultipartRequest("POST", uri);
      request.headers["Authorization"] =
          "Bearer ${UserSession.token}";
      request.files.add(
        http.MultipartFile.fromBytes(
          "avatar",
          bytes,
          filename: "avatar.jpg",
        ),
      );

      final response = await request.send();

      if (response.statusCode != 200) {
        throw Exception("Avatar upload failed");
      }

      // ✅ REFRESH USER DATA (IMPORTANT)
      await auth.fetchMe();

      // ✅ CLEAR LOCAL PREVIEW AFTER SERVER CONFIRM
      setState(() {
        localAvatar = null;
      });

    } catch (e) {
      debugPrint("Avatar upload error: $e");
    } finally {
      if (mounted) {
        setState(() => uploading = false);
      }
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // ================= REDIRECT IF LOGGED OUT =================
    if (!auth.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const RegisterPage()),
          (_) => false,
        );
      });
      return const SizedBox.shrink();
    }

    // ================= AVATAR SOURCE (CACHE-BUSTED) =================
    ImageProvider? avatarImage;

    if (localAvatar != null) {
      avatarImage = MemoryImage(localAvatar!);
    } else if (auth.avatarUrl != null && auth.avatarUrl!.isNotEmpty) {
      avatarImage = NetworkImage(
        "${auth.avatarUrl!}?v=${DateTime.now().millisecondsSinceEpoch}",
      );
    }

    return Scaffold(
      backgroundColor: colors.primary,
      appBar: AppBar(
        backgroundColor: colors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: _bottomNav(context, colors),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // ================= AVATAR =================
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 56,
                            backgroundColor: colors.surfaceVariant,
                            backgroundImage: avatarImage,
                            child: avatarImage == null
                                ? Icon(Icons.person,
                                    size: 60,
                                    color: colors.onSurface)
                                : null,
                          ),
                          GestureDetector(
                            onTap: uploading ? null : _changeProfilePicture,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: colors.primary,
                              child: uploading
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(Icons.edit,
                                      size: 18,
                                      color: colors.onPrimary),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Text(auth.name ?? "User",
                          style: theme.textTheme.titleLarge),
                      Text(auth.email ?? "",
                          style: theme.textTheme.bodyMedium),

                      const SizedBox(height: 32),

                      _menuCard(
                        context,
                        Icons.credit_card,
                        "Payment History",
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PaymentHistoryPage(),
                          ),
                        ),
                      ),

                      _menuCard(
                        context,
                        Icons.receipt_long,
                        "Order History",
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReservationListPage(),
                          ),
                        ),
                      ),

                      _menuCard(
                        context,
                        Icons.settings,
                        "Setting",
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingPage(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text("Log out"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= MENU CARD =================
  Widget _menuCard(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.surfaceVariant,
                child: Icon(icon, color: colors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(title)),
              Icon(Icons.arrow_forward_ios,
                  size: 16, color: colors.onSurface),
            ],
          ),
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _bottomNav(BuildContext context, ColorScheme colors) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navItem(Icons.home, "Home", () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }, colors),
          _navItem(Icons.fastfood, "Food", () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const FoodPage()),
            );
          }, colors),
          _navItem(Icons.search, "Search", () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            );
          }, colors),
          _navItem(Icons.person, "Account", () {}, colors, active: true),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    VoidCallback onTap,
    ColorScheme colors, {
    bool active = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color:
                active ? colors.onPrimary : colors.onPrimary.withOpacity(0.7),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: active
                  ? colors.onPrimary
                  : colors.onPrimary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
