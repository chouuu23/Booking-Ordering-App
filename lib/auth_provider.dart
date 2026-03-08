import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'user_session.dart';

class AuthProvider extends ChangeNotifier {
  String? _name;
  String? _email;
  String? _phone;
  String? _avatarUrl;

  // ===============================
  // GETTERS
  // ===============================
  String? get name => _name;
  String? get email => _email;
  String? get phone => _phone;
  String? get avatarUrl => _avatarUrl;

  bool get isLoggedIn => UserSession.token != null;
  String? get token => UserSession.token;

  static const String _baseUrl =
      "https://lychou19.pythonanywhere.com";

  // ===============================
  // SET USER (AFTER LOGIN)
  // ===============================
  Future<void> setUser({
    required String name,
    required String email,
    String? phone,
    String? avatarUrl,
  }) async {
    _name = name;
    _email = email;
    _phone = phone;
    _avatarUrl = avatarUrl;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", name);
    await prefs.setString("email", email);
    if (phone != null) await prefs.setString("phone", phone);
    if (avatarUrl != null) await prefs.setString("avatar_url", avatarUrl);

    notifyListeners();
  }

  // ===============================
  // FETCH USER FROM API (/api/me/)
  // ===============================
  Future<void> fetchMe() async {
    if (UserSession.token == null) return;

    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/api/me/"),
        headers: {
          "Authorization": "Bearer ${UserSession.token}",
          "Accept": "application/json",
        },
      );

      if (response.statusCode != 200) {
        debugPrint("fetchMe failed: ${response.body}");
        return;
      }

      final data = jsonDecode(response.body);

      _name = data["username"];
      _email = data["email"];
      _phone = data["phone"];
      _avatarUrl = data["avatar_url"];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("name", _name ?? "");
      await prefs.setString("email", _email ?? "");
      if (_phone != null) {
        await prefs.setString("phone", _phone!);
      }
      if (_avatarUrl != null) {
        await prefs.setString("avatar_url", _avatarUrl!);
      }

      notifyListeners();
    } catch (e) {
      debugPrint("fetchMe error: $e");
    }
  }

  // ===============================
  // LOAD USER FROM LOCAL STORAGE
  // ===============================
  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    _name = prefs.getString("name");
    _email = prefs.getString("email");
    _phone = prefs.getString("phone");
    _avatarUrl = prefs.getString("avatar_url");

    notifyListeners();
  }

  // ===============================
  // LOGOUT
  // ===============================
  Future<void> logout() async {
    UserSession.logout();

    _name = null;
    _email = null;
    _phone = null;
    _avatarUrl = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}
