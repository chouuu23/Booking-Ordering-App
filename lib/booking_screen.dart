import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'table_screen.dart';
import 'package:http/http.dart' as http;

// ============================================================================
//                           BOOKING MODEL
// ============================================================================

class BookingItem {
  final int id;
  final int guests;
  final String date;
  final String time;
  final String customerName;
  final String customerPhone;
  final String createdAt;
  

  BookingItem({
    required this.id,
    required this.guests,
    required this.date,
    required this.time,
    required this.customerName,
    required this.customerPhone,
    required this.createdAt,
  });

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      id: json['id'],
      guests: json['guests'],
      date: json['date'],
      time: json['time'],
      customerName: json['customer_name'] ?? "",
      customerPhone: json['customer_phone'] ?? "",
      createdAt: json['created_at'],
    );
  }
}

// ============================================================================
//                           FETCH ALL BOOKINGS
// ============================================================================

Future<List<BookingItem>> fetchBookings() async {
  final url = Uri.parse("http://127.0.0.1:8000/api/bookings/");
  final res = await http.get(url);

  if (res.statusCode == 200) {
    final List data = jsonDecode(res.body);
    return data.map((x) => BookingItem.fromJson(x)).toList();
  } else {
    throw Exception("Failed to load bookings");
  }
}

// ============================================================================
//                           CREATE NEW BOOKING
// ============================================================================
// NOTE: This function is called from UserInfoScreen ONLY.

Future<bool> createBooking({
  required int guests,
  required String date,
  required String time,
  required String customerName,
  required String customerPhone,
}) async {
  final url = Uri.parse("http://127.0.0.1:8000/api/bookings/");

  final body = {
    "guests": guests.toString(),
    "date": date,
    "time": time,
    "customer_name": customerName,
    "customer_phone": customerPhone,
  };

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(body),
  );

  return response.statusCode == 201;
}

// ============================================================================
//                           BOOKING FORM PAGE
// ============================================================================

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int guests = 4;
  int selectedDateIndex = 0;
  String? selectedTime;

  List<DateTime> dateList = List.generate(
    7,
    (index) => DateTime.now().add(Duration(days: index)),
  );

  final List<String> timeSlots = [
    "09:00", "09:30", "10:00", "10:30",
    "11:00", "11:30", "12:00", "12:30",
    "13:00", "13:30", "14:00", "14:30",
    "15:00", "15:30", "16:00", "16:30",
    "17:00", "17:30", "18:00", "18:30",
    "19:00", "19:30", "20:00", "20:30",
  ];

  // ========================================================================
  //                           GO TO TABLE SCREEN
  // ========================================================================

  Future<void> sendBooking() async {
    final date = DateFormat('yyyy-MM-dd').format(dateList[selectedDateIndex]);
    final time = "$selectedTime:00";

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TableBookingScreen(
          guests: guests,
          date: date,
          time: time,
          foodList: [],
        ),
      ),
    );
  }

  // ========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book a Table"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Guests", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            buildGuestSelector(),
            const SizedBox(height: 25),

            const Text("Date", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            buildDateSelector(),
            const SizedBox(height: 25),

            const Text("Time", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            buildTimeSlots(),

            const Spacer(),
            buildContinueButton(),
          ],
        ),
      ),
    );
  }

  // ---------------- Guest Selector -----------------

  Widget buildGuestSelector() {
    return Row(
      children: [
        buttonCircle(Icons.remove, () => setState(() => guests--)),
        const SizedBox(width: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Text("$guests", style: const TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 20),
        buttonCircle(Icons.add, () => setState(() => guests++)),
      ],
    );
  }

  Widget buttonCircle(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFFFFA56C),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  // ---------------- Date Selector -----------------

  Widget buildDateSelector() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dateList.length,
        itemBuilder: (context, index) {
          final isSelected = selectedDateIndex == index;
          final date = dateList[index];

          return GestureDetector(
            onTap: () => setState(() => selectedDateIndex = index),
            child: Container(
              width: 90,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFA56C) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(DateFormat('EEE').format(date),
                      style: TextStyle(color: isSelected ? Colors.white : Colors.black)),
                  Text(DateFormat('d MMM').format(date),
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- Time Slots -----------------

  Widget buildTimeSlots() {
    return Expanded(
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.4,
        ),
        itemCount: timeSlots.length,
        itemBuilder: (context, index) {
          final time = timeSlots[index];
          final isSelected = selectedTime == time;

          return GestureDetector(
            onTap: () => setState(() => selectedTime = time),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFA56C) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                time,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- Continue Button -----------------

  Widget buildContinueButton() {
    final enabled = selectedTime != null;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? const Color(0xFFFFA56C) : const Color(0xFFFFC7A0),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: enabled ? sendBooking : null,
        child: const Text("Continue", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

// ============================================================================
//                           BOOKING LIST PAGE
// ============================================================================

class BookingListPage extends StatelessWidget {
  const BookingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Bookings"),
      ),
      body: FutureBuilder<List<BookingItem>>(
        future: fetchBookings(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snapshot.data!;

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final b = list[i];
              return ListTile(
                title: Text("Guests: ${b.guests} | Time: ${b.time}"),
                subtitle: Text("${b.date} - ${b.customerName}"),
                trailing: Text("#${b.id}"),
              );
            },
          );
        },
      ),
    );
  }
}
