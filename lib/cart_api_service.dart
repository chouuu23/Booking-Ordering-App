import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cart_model.dart';
import 'user_session.dart';
import 'api_config.dart';

class CartApiService {
  static const String baseUrl = ApiConfig.baseUrl;
  static Map<String, String> _headers() => {
        "Authorization": "Bearer ${UserSession.token}",
        "Content-Type": "application/json",
      };

  // ================= GET CART =================
  static Future<List<CartItem>> fetchCart() async {
    final response = await http.get(
      Uri.parse("$baseUrl/carts/"),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => CartItem.fromJson(e)).toList();
    }

    throw Exception("Failed to load cart");
  }
  // ================= UPDATE CART ITEM =================
  static Future<void> updateCart({
  required int cartId,
  required int quantity,
  }) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/carts/$cartId/"),
      headers: _headers(),
      body: jsonEncode({
        "quantity": quantity,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update cart: ${response.body}");
    }
  }



  // ================= ADD TO CART =================
  static Future<void> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/carts/"),
      headers: _headers(),
      body: jsonEncode({
        "product_id": productId,
        "quantity": quantity,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.body);
    }
    
  }
}
