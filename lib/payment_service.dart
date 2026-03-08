import 'dart:convert';
import 'package:http/http.dart' as http;

import 'payment_model.dart';
import 'user_session.dart';
import 'api_config.dart';

class PaymentApiService {
  static const String baseUrl = "${ApiConfig.baseUrl}";

  // ===============================
  // GET ALL PAYMENTS (CURRENT USER)
  // ===============================
  static Future<List<Payment>> fetchPayments() async {
  final response = await http.get(
    Uri.parse("${ApiConfig.baseUrl}/payments/"),
    headers: {
      "Authorization": "Bearer ${UserSession.token}",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode != 200) {
    throw Exception("Failed to load payments: ${response.body}");
  }

  final List data = jsonDecode(response.body);
  return data.map((e) => Payment.fromJson(e)).toList();
}




  static Future<void> createPayment(Map<String, dynamic> body) async {
  final response = await http.post(
    Uri.parse("${ApiConfig.baseUrl}/payments/"),
    headers: {
      "Authorization": "Bearer ${UserSession.token}",
      "Content-Type": "application/json",
    },
    body: jsonEncode(body),
  );

  if (response.statusCode != 201) {
    throw Exception("Failed to create payment: ${response.body}");
  }
}
}