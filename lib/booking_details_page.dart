import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'booking_screen.dart';
import 'user_session.dart';
import 'api_config.dart';

/// =======================
/// FETCH BOOKING BY ID
/// =======================
Future<BookingItem> fetchBookingById(int id) async {
  final response = await http.get(
    Uri.parse("${ApiConfig.baseUrl}/bookings/$id/"),
    headers: {
      "Authorization": "Bearer ${UserSession.token}",
    },
  );

  if (response.statusCode == 200) {
    return BookingItem.fromJson(jsonDecode(response.body));
  } else {
    throw Exception("Failed to load booking");
  }
}

/// =======================
/// BOOKING DETAILS PAGE
/// =======================
class BookingDetailsPage extends StatelessWidget {
  final int bookingId;

  const BookingDetailsPage({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Details"),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<BookingItem>(
        future: fetchBookingById(bookingId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final booking = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row("Customer", booking.customerName),
                    _row("Phone", booking.customerPhone),
                    _row("Guests", booking.guests.toString()),
                    _row("Date", booking.date),
                    _row("Time", booking.time),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
