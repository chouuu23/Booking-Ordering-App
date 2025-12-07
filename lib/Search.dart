import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'Food.dart';


class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();

  final List<String> categories = [
    "burger",
    "vegetarian",
    "healthy",
    "wrap",
    "fast food",
    "salad",
    "snack",
    "sandwich",
    "sushi",
    "desserts",
    "thai",
    "lunch",
    "pizza",
    "kebab",
    "breakfast",
    "wings",
    "desserts",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: true,
        title: const Text(
          "Search",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      // ---------------- BODY ----------------
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SEARCH BAR
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: "Search",
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // CATEGORY CHIPS
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: categories.map((cat) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      cat,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),

      // ---------------- BOTTOM NAV ----------------
      bottomNavigationBar: Container(
        height: 70,
        decoration: const BoxDecoration(
          color: Color(0xFFFFA56C),
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            navButton(
              context,
              Icons.home,
              "Home",
              false,
              () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HomeScreen()));
              },
            ),

            navButton(
              context,
              Icons.fastfood,
              "Food",
              false,
              () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FoodPage()));
              },
            ),

            navButton(
              context,
              Icons.search,
              "Search",
              true, // ACTIVE PAGE
              () {},
            ),

            navButton(
              context,
              Icons.person,
              "Account",
              false,
              () {},
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- NAV BUTTON WIDGET ----------------
  Widget navButton(
      BuildContext context,
      IconData icon,
      String label,
      bool active,
      Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: 28,
              color: active ? Colors.white : Colors.black54),
          Text(label,
              style: TextStyle(
                  color: active ? Colors.white : Colors.black54)),
        ],
      ),
    );
  }
}
