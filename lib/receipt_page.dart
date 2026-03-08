import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'cart_model.dart';
import 'payment.dart';
import 'api_config.dart';
import 'user_session.dart';

class ReceiptPage extends StatelessWidget {
  final String address;
  final String name;
  final String phone;
  final double deliveryFee;
  final List<CartItem> foodList;

  const ReceiptPage({
    super.key,
    required this.address,
    required this.name,
    required this.phone,
    required this.deliveryFee,
    required this.foodList,
  });

  // ================= CREATE BOOKING =================
  Future<int?> _createBooking() async {
    final token = UserSession.token;
    if (token == null) return null;

    final now = DateTime.now();
    final date =
        "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final time =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00";

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/bookings/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        // ✅ REQUIRED BY BACKEND
        "guests": 1,
        "date": date,
        "time": time,

        // ✅ CUSTOMER INFO
        "customer_name": name,
        "customer_phone": phone,
        "address": address,

        // ✅ ORDER ITEMS
        "items": foodList
            .map((i) => {
                  "product": i.productId,
                  "quantity": i.quantity,
                })
            .toList(),
      }),
    );

    if (response.statusCode != 201) {
      debugPrint("BOOKING CREATE FAILED: ${response.body}");
      return null;
    }

    return jsonDecode(response.body)["id"];
  }

  @override
  Widget build(BuildContext context) {
    final double subtotal = foodList.fold(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
    final double total = subtotal + deliveryFee;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        title: const Text(
          "MOJI FOOD",
          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _card(
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(address,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("$name · $phone",
                                  style:
                                      const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _card(
                    child: Column(
                      children: foodList
                          .map(
                            (item) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      "${item.name} x${item.quantity}"),
                                  Text(
                                    "\$${(item.price * item.quantity).toStringAsFixed(2)}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _card(
                    child: Column(
                      children: [
                        _summaryRow(
                            "Subtotal", subtotal.toStringAsFixed(2)),
                        const SizedBox(height: 8),
                        _summaryRow("Delivery fee",
                            deliveryFee.toStringAsFixed(2)),
                        const Divider(height: 32),
                        _summaryRow("Total", total.toStringAsFixed(2),
                            bold: true, big: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= PAYMENT BUTTON =================
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: () async {
                  final bookingId = await _createBooking();

                  if (bookingId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Failed to create booking")),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QrPaymentScreen(
                        bookingId: bookingId,
                        amount: total,
                        method: "ABA",
                        userName: name,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Payment",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
      ),
      child: child,
    );
  }

  Widget _summaryRow(String label, String value,
      {bool bold = false, bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: big ? 18 : 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text("\$$value",
            style: TextStyle(
                fontSize: big ? 18 : 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}
