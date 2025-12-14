import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReceiptPage extends StatefulWidget {
  final int receiptId;

  const ReceiptPage({super.key, required this.receiptId});

  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage> {
  Map<String, dynamic>? receipt;
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchReceipt();
  }

  Future<void> fetchReceipt() async {
  final url = Uri.parse(
    "http://192.168.1.10:8000/api/receipts/${widget.receiptId}/",
  );

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        receipt = jsonDecode(response.body);
        loading = false;
      });
    } else {
      setState(() {
        error = true;
      });
    }
  } catch (e) {
    setState(() {
      error = true;
    });
  }
}


  // ---------------- UI BUILD ----------------

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (error || receipt == null) {
      return const Scaffold(
        body: Center(child: Text("Failed to load receipt")),
      );
    }

    final items = receipt!["items"] as List<dynamic>;
    final subtotal = receipt!["subtotal"];
    final deliveryFee = receipt!["delivery_fee"];
    final totalAmount = receipt!["total_amount"];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // Moji Logo
          Column(
            children: [
              const SizedBox(height: 10),
              Image.asset(
                "assets/images/LOGO.png",
                height: 80,
              ),
              const SizedBox(height: 5),
              const Text(
                "MOJI FOOD",
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Delivered on ${formatDate(receipt!["delivered_at"])}",
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(),

          // Location
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, size: 22),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Delivered to",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      receipt!["delivered_to"],
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                )
              ],
            ),
          ),

          const Divider(),

          // ITEMS LIST
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                for (var item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item["name"]),
                        Text("\$${item["price"]}"),
                      ],
                    ),
                  ),

                const SizedBox(height: 10),
                const Divider(),

                // Subtotal
                _priceRow("Subtotal", subtotal),
                _priceRow("Delivery fees", deliveryFee),

                const SizedBox(height: 6),

                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Total (incl. VAT)",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    // Styled amount
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "\$${totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),

          const Divider(),

          // PAYMENT BUTTON
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Payment",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, dynamic amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text("\$${amount.toString()}"),
        ],
      ),
    );
  }

  // Format datetime to “19 Aug 16:32”
  String formatDate(String iso) {
    final dateTime = DateTime.parse(iso);
    return "${dateTime.day} "
        "${_monthName(dateTime.month)} "
        "${dateTime.year}  "
        "${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  String _monthName(int m) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return months[m - 1];
  }
}
