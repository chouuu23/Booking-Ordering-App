import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  // ===============================
  // JWT TOKENS
  // ===============================
  static String? _accessToken;
  static String? _refreshToken;

  // ===============================
  // OPTIONAL USER INFO (LOADED LATER)
  // ===============================
  static String? userName;
  static String? userEmail;
  static Uint8List? profileImageBytes;

  // ===============================
  // GETTERS
  // ===============================
  static String? get token => _accessToken;

  static bool get isLoggedIn =>
      _accessToken != null && _accessToken!.isNotEmpty;

  // ===============================
  // SAVE LOGIN (TOKENS ONLY)
  // ===============================
  static Future<void> saveLogin({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("access", accessToken);
    await prefs.setString("refresh", refreshToken);
  }

  // ===============================
  // RESTORE LOGIN (ON APP START)
  // ===============================
  static Future<void> restoreLogin() async {
    final prefs = await SharedPreferences.getInstance();

    _accessToken = prefs.getString("access");
    _refreshToken = prefs.getString("refresh");
  }

  // ===============================
  // SAVE USER PROFILE (AFTER /api/me/)
  // ===============================
  static Future<void> saveUserProfile({
    required String name,
    required String email,
  }) async {
    userName = name;
    userEmail = email;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", name);
    await prefs.setString("email", email);
  }

  // ===============================
  // RESTORE USER PROFILE
  // ===============================
  static Future<void> restoreUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString("name");
    userEmail = prefs.getString("email");
  }

  // ===============================
  // LOGOUT (CLEAR MEMORY + STORAGE)
  // ===============================
  static Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    userName = null;
    userEmail = null;
    profileImageBytes = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ===============================
  // AUTH HEADER
  // ===============================
  static Map<String, String> authHeader() {
    if (!isLoggedIn) {
      throw Exception("User not authenticated");
    }

    return {
      "Authorization": "Bearer $_accessToken",
      "Content-Type": "application/json",
    };
  }
}
