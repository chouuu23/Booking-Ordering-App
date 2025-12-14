import 'dart:typed_data';

class UserSession {
  static String? userName;
  static String? userEmail;

  // Store image bytes here (works on web & mobile)
  static Uint8List? profileImageBytes;

  static void saveUser(String name, String email) {
    userName = name;
    userEmail = email;
  }

  static void logout() {
    userName = null;
    userEmail = null;
    profileImageBytes = null;
  }
}
