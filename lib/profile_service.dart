import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'auth_provider.dart';

class ProfileApiService {
  static Future<String> uploadAvatar({
    required Uint8List bytes,
    required String token,
  }) async {
    final uri = Uri.parse(
      "https://lychou19.pythonanywhere.com/api/profile/avatar/"
    );

    final request = http.MultipartRequest("POST", uri);
    request.headers["Authorization"] = "Bearer $token";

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

    final body = await response.stream.bytesToString();
    return body; // contains avatar_url
  }
}
