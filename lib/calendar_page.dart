import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selectedDate = DateTime.now();

  // Mock events (replace with API later)
  final Map<String, List<String>> events = {
    "2025-12-14": ["Burger Promo", "Cake Order"],
    "2025-12-16": ["Drink Discount"],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),

      appBar: AppBar(
        title: const Text(
          "Calendar",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: Column(
        children: [
          _calendarHeader(),
          _calendarGrid(),
          const SizedBox(height: 16),
          _eventSection(),
        ],
      ),
    );
  }

  // =============================
  // HEADER (MONTH + YEAR)
  // =============================
  Widget _calendarHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat("MMMM yyyy").format(selectedDate),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Icon(Icons.calendar_month, color: Colors.orange),
        ],
      ),
    );
  }

  // =============================
  // CALENDAR GRID
  // =============================
  Widget _calendarGrid() {
    final daysInMonth =
        DateUtils.getDaysInMonth(selectedDate.year, selectedDate.month);
    final firstDay =
        DateTime(selectedDate.year, selectedDate.month, 1).weekday;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInMonth + firstDay - 1,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            if (index < firstDay - 1) {
              return const SizedBox();
            }

            final day = index - firstDay + 2;
            final date = DateTime(
                selectedDate.year, selectedDate.month, day);

            final isSelected = DateUtils.isSameDay(date, selectedDate);
            final hasEvent =
                events.containsKey(DateFormat("yyyy-MM-dd").format(date));

            return GestureDetector(
              onTap: () => setState(() => selectedDate = date),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? Colors.orange : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      "$day",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    if (hasEvent)
                      Positioned(
                        bottom: 6,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =============================
  // EVENTS LIST
  // =============================
  Widget _eventSection() {
    final key = DateFormat("yyyy-MM-dd").format(selectedDate);
    final dayEvents = events[key] ?? [];

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: dayEvents.isEmpty
            ? const Center(
                child: Text(
                  "No events for this day",
                  style: TextStyle(color: Colors.black45),
                ),
              )
            : ListView.builder(
                itemCount: dayEvents.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            dayEvents[index],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
