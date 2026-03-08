import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_session.dart';
import 'api_config.dart';

class FavoriteService {
  static const String baseUrl = "${ApiConfig.baseUrl}/favorites/";


  // ================= GET FAVORITES =================
  Future<List<dynamic>> fetchFavorites() async {
    final token = UserSession.token;

    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Failed to load favorites");
  }

  // ================= ADD FAVORITE =================
  Future<void> addFavorite(int productId) async {
    final token = UserSession.token;

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"product_id": productId}),
    );

    if (response.statusCode != 201) {
      throw Exception("Failed to add favorite");
    }
  }

  // ================= REMOVE FAVORITE =================
  Future<void> removeFavorite(int favoriteId) async {
    final token = UserSession.token;

    final response = await http.delete(
      Uri.parse("$baseUrl$favoriteId/"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 204) {
      throw Exception("Failed to remove favorite");
    }
  }
}
