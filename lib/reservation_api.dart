import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'reservation_model.dart';
import 'user_session.dart';

final String baseUrl = ApiConfig.baseUrl;

Future<List<Reservation>> fetchReservations() async {
  final response = await http.get(
    Uri.parse("$baseUrl/reservations/"),
    headers: {
      "Authorization": "Bearer ${UserSession.token}",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return data.map((e) => Reservation.fromJson(e)).toList();
  } else {
    throw Exception("Failed to load reservations");
  }
}

Future<Reservation> fetchReservationById(int id) async {
  final response = await http.get(
    Uri.parse("$baseUrl/reservations/$id/"),
    headers: {
      "Authorization": "Bearer ${UserSession.token}",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    return Reservation.fromJson(jsonDecode(response.body));
  } else {
    throw Exception("Failed to load reservation details");
  }
}
