import 'package:flutter/material.dart';

import 'reservation_model.dart';
import 'reservation_api.dart';
import 'reservation_details_page.dart';

class ReservationListPage extends StatefulWidget {
  const ReservationListPage({super.key});

  @override
  State<ReservationListPage> createState() => _ReservationListPageState();
}

class _ReservationListPageState extends State<ReservationListPage> {
  late Future<List<Reservation>> _reservationsFuture;

  /// 0 = All, 1 = 1 Day, 7 = 7 Days, 30 = 1 Month
  int _selectedDays = 0;

  @override
  void initState() {
    super.initState();
    _reservationsFuture = fetchReservations();
  }

  /// ================= FILTER LOGIC =================
  List<Reservation> _filterByDays(List<Reservation> reservations) {
    if (_selectedDays == 0) return reservations;

    final now = DateTime.now();

    return reservations.where((r) {
      final reservationDate = DateTime.parse(r.date);
      final diffDays = now.difference(reservationDate).inDays;
      return diffDays <= _selectedDays;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1E8),

      appBar: AppBar(
        backgroundColor: Colors.orange.shade100,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("My Orders"),
      ),

      body: Column(
        children: [
          _filterButtons(),

          Expanded(
            child: FutureBuilder<List<Reservation>>(
              future: _reservationsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final allReservations = snapshot.data ?? [];
                final filteredReservations =
                    _filterByDays(allReservations);

                if (filteredReservations.isEmpty) {
                  return const Center(child: Text("No orders found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredReservations.length,
                  itemBuilder: (context, index) {
                    final order = filteredReservations[index];

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),

                        /// TABLE NAME
                        title: Text(
                          order.tableName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        /// DETAILS
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),

                            /// DATE & TIME
                            Text("${order.date} • ${order.time}"),

                            const SizedBox(height: 4),

                            /// GUESTS & ITEMS
                            Text(
                              "${order.guests} guests • ${order.items.length} items",
                              style:
                                  const TextStyle(color: Colors.black54),
                            ),

                            const SizedBox(height: 6),

                            /// TOTAL PRICE
                            Text(
                              "Total: \$${order.totalPrice}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        trailing: const Icon(Icons.chevron_right),

                        /// NAVIGATE TO DETAILS
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReservationDetailsPage(
                                reservationId: order.id,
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
          ),
        ],
      ),
    );
  }

  /// ================= FILTER BUTTONS UI =================
  Widget _filterButtons() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _filterChip("All", 0),
          const SizedBox(width: 8),
          _filterChip("1 Day", 1),
          const SizedBox(width: 8),
          _filterChip("7 Days", 7),
          const SizedBox(width: 8),
          _filterChip("1 Month", 30),
        ],
      ),
    );
  }

  Widget _filterChip(String label, int days) {
    final bool selected = _selectedDays == days;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: Colors.orange.shade300,
      onSelected: (_) {
        setState(() {
          _selectedDays = days;
        });
      },
    );
  }
}
