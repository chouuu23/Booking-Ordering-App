import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'user_session.dart';
import 'order_details_page.dart';
import 'api_config.dart';

/// =======================
/// ORDER MODEL (LIST VIEW)
/// =======================
class Order {
  final int id;
  final String createdAt;
  final double totalAmount;

  Order({
    required this.id,
    required this.createdAt,
    required this.totalAmount,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      createdAt: json['created_at'],
      totalAmount: double.parse(json['total_amount'].toString()),
    );
  }
}

/// =======================
/// FETCH MY ORDERS (USER)
/// =======================
Future<List<Order>> fetchMyOrders() async {
  final token = UserSession.token;

  final response = await http.get(
    Uri.parse("${ApiConfig.baseUrl}/orders/my/"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return data.map((e) => Order.fromJson(e)).toList();
  } else {
    throw Exception("Failed to load order history");
  }
}

/// =======================
/// ORDER HISTORY PAGE
/// =======================
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,

      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: FutureBuilder<List<Order>>(
        future: fetchMyOrders(),
        builder: (context, snapshot) {
          /// ===== LOADING =====
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          /// ===== ERROR =====
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final orders = snapshot.data!;

          /// ===== EMPTY =====
          if (orders.isEmpty) {
            return const Center(
              child: Text("No orders found"),
            );
          }

          /// ===== LIST =====
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),

                  title: Text(
                    "Order #${order.id}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      order.createdAt,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),

                  trailing: Text(
                    "\$${order.totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailsPage(
                          orderId: order.id, // ✅ CORRECT
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
