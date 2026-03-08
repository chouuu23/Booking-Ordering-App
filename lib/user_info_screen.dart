import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';
import 'cart_model.dart';
import 'table_model.dart';
import 'reservation_list_page.dart';
import 'payment.dart';
import 'home_screen.dart';
import 'user_session.dart';
import 'Food.dart';
import 'booking_model.dart'; // ✅ ADD THIS

class UserInfoScreen extends StatefulWidget {
  final int guests;
  final String date;
  final String time;
  final List<SelectedTable> selectedTables;
  final List<CartItem> foodList;
  final double totalAmount;

  const UserInfoScreen({
    super.key,
    required this.guests,
    required this.date,
    required this.time,
    required this.selectedTables,
    required this.foodList,
    required this.totalAmount,
  });

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isLoading = false;

  // ================= LOAD USER =================
  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final token = UserSession.token;
    if (token == null) return;

    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/me/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200 && mounted) {
      final data = jsonDecode(response.body);
      nameController.text = data["username"] ?? "";
      phoneController.text = data["phone"] ?? "";
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // =========================================================
  // ✅ SAVE BOOKING LOCALLY (Pay at Shop)
  // =========================================================
  Future<void> _saveBookingLocally() async {
    final booking = BookingModel(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      guests: widget.guests,
      date: widget.date,
      time: widget.time,
      table:
          widget.selectedTables.map((t) => "Table ${t.id}").join(", "),
      items: widget.foodList
          .map((i) => {
                "name": i.name,
                "qty": i.quantity,
                "price": i.price,
              })
          .toList(),
      total: widget.totalAmount,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      "booking_data",
      jsonEncode(booking.toJson()),
    );
  }

  // =========================================================
  // PAY AT SHOP → SAVE + API + HOME
  // =========================================================
  Future<void> _payAtShop() async {
    final token = UserSession.token;
    if (token == null) return;

    if (widget.foodList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items selected")),
      );
      return;
    }

    setState(() => isLoading = true);

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/pay-at-shop/"),

      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "table": widget.selectedTables.first.id,
        "guests": widget.guests,
        "date": widget.date,
        "time": widget.time,
        "items": widget.foodList
            .map((i) => {
                  "product": i.productId,
                  "quantity": i.quantity,
                })
            .toList(),
      }),
    );

    setState(() => isLoading = false);

    if (response.statusCode == 201 && mounted) {
      // ✅ SAVE BOOKING LOCALLY
      await _saveBookingLocally();

      // ✅ GO HOME
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ${response.body}")),
      );
    }
  }

  // =========================================================
  // PAY NOW → OLD SYSTEM (UNCHANGED)
  // =========================================================
  Future<int?> _createBookingForPayNow() async {
    final token = UserSession.token;
    if (token == null) return null;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/bookings/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "guests": widget.guests,
        "date": widget.date,
        "time": widget.time,
        "customer_name": nameController.text.trim(),
        "customer_phone": phoneController.text.trim(),
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body)["id"];
    }

    return null;
  }

  // =========================================================
  // PAYMENT DIALOG
  // =========================================================
  void _showPaymentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Choose Payment Method"),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _payAtShop();
            },
            child: const Text("Pay at Shop"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final bookingId = await _createBookingForPayNow();
              if (bookingId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Failed to create booking")),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QrPaymentScreen(
                    bookingId: bookingId,
                    amount: widget.totalAmount,
                    method: "ABA",
                    userName: nameController.text.trim(),
                  ),
                ),
              );
            },
            child: const Text("Pay Now"),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // UI
  // =========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.red,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _input(nameController, "Customer Name"),
                  const SizedBox(height: 12),
                  _input(phoneController, "Phone Number",
                      type: TextInputType.phone),
                  const SizedBox(height: 24),
                  _summaryCard(),
                  const SizedBox(height: 16),
                  _foodList(),
                  const SizedBox(height: 16),
                  _totalCard(),
                  const SizedBox(height: 12),
                  _addMoreButton(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : _showPaymentDialog,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "OK",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= HELPERS =================
  Widget _input(TextEditingController c, String hint,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _summaryCard() {
    return Card(
      child: Column(
        children: [
          _row("Guests", widget.guests.toString()),
          _row("Date", widget.date),
          _row("Time", widget.time),
          _row(
            "Table",
            widget.selectedTables.map((t) => "Table ${t.id}").join(", "),
          ),
        ],
      ),
    );
  }

  Widget _foodList() {
    if (widget.foodList.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Column(
        children: widget.foodList
            .map((i) => _row(
                "${i.name} x${i.quantity}",
                "\$${(i.price * i.quantity).toStringAsFixed(2)}"))
            .toList(),
      ),
    );
  }

  Widget _totalCard() {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Total Payment",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              "\$${widget.totalAmount.toStringAsFixed(2)}",
              style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String l, String v) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l),
          Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _addMoreButton() {
    return OutlinedButton.icon(
      icon: const Icon(Icons.add),
      label: const Text("Add More"),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodPage(
              isAddMore: true,
              existingFoods: widget.foodList,
            ),
          ),
        );
      },
    );
  }
}
