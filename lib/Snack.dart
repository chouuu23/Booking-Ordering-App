import 'package:flutter/material.dart';
import 'Food.dart';
import 'Drink.dart';
import 'Cake.dart';
import 'home_screen.dart';
// import 'Search.dart';

class SnackPage extends StatefulWidget {
  const SnackPage({super.key});

  @override
  State<SnackPage> createState() => _SnackPageState();
}

class _SnackPageState extends State<SnackPage> {
  String selectedCategory = "Snack";

  final List<Map<String, dynamic>> snacks = [
    {"name": "French Fries", "price": "\$1.50", "image": "assets/images/snack1.jpg"},
    {"name": "Potato Chips", "price": "\$1.20", "image": "assets/images/snack2.jpg"},
    {"name": "Chicken Nuggets", "price": "\$2.80", "image": "assets/images/snack3.jpg"},
    {"name": "Hot Dog", "price": "\$2.10", "image": "assets/images/crosant.jpg"},
    {"name": "Popcorn", "price": "\$1.00", "image": "assets/images/cookie.jpg"},
    {"name": "Garlic Bread", "price": "\$1.70", "image": "assets/images/donat.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "MOJI FOOD",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFDC6B2F),
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            // category row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                categoryButton("Food"),
                categoryButton("Snack"),
                categoryButton("Drink"),
                categoryButton("Cake"),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              "Snack Menu",
              style: TextStyle(
                fontSize: 26,
                color: Color(0xFFDC6B2F),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snacks.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 250,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
              ),
              itemBuilder: (context, i) => snackCard(snacks[i]),
            ),
          ],
        ),
      ),

      // bottom navigation bar
      bottomNavigationBar: Container(
        height: 70,
        decoration: const BoxDecoration(
          color: Color(0xFFFFA56C),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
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
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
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
                  MaterialPageRoute(builder: (_) => const FoodPage()),
                );
              },
            ),

            navButton(
              context,
              Icons.local_play, // snack-like icon
              "Snack",
              true, // active on this page
              () {},
            ),

            navButton(
              context,
              Icons.local_drink,
              "Drink",
              false,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DrinkPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // category button with navigation
  Widget categoryButton(String title) {
    bool isSelected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        if (title == "Food") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodPage()));
          return;
        }
        if (title == "Snack") {
          setState(() => selectedCategory = title);
          return;
        }
        // For "Snack" or other non-navigating categories, just highlight
        if (title == "Drink") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const DrinkPage()));
          return;
        }
        if (title == "Cake") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CakePage()));
          return;
        }

        
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFD9B3) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.orange : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // snack card
  Widget snackCard(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Text(
              s["price"],
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              s["image"],
              height: 90,
              width: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 40),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            s["name"],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: 120,
            height: 36,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                "Order Now",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // nav button helper
  Widget navButton(BuildContext context, IconData icon, String label, bool active, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: active ? Colors.white : Colors.black54),
          Text(label, style: TextStyle(color: active ? Colors.white : Colors.black54)),
        ],
      ),
    );
  }
}
