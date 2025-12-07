import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'Food.dart';
import 'Drink.dart';
import 'Snack.dart';

class CakePage extends StatefulWidget {
  const CakePage({super.key});

  @override
  State<CakePage> createState() => _CakePageState();
}

class _CakePageState extends State<CakePage> {
  String selectedCategory = "Cake";

  final List<Map<String, dynamic>> cakes = [
    {"name": "Chocolate Cake", "price": "\$4.50", "image": "assets/images/cake1.jpg"},
    {"name": "Strawberry Cake", "price": "\$4.00", "image": "assets/images/cake2.jpg"},
    {"name": "Cream Cake", "price": "\$3.50", "image": "assets/images/cake3.jpg"},
    {"name": "Birthday Cake", "price": "\$6.00", "image": "assets/images/cake4.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ---------------- APP BAR ----------------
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

      // ---------------- BODY ----------------
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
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
              "Cakes",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFFDC6B2F),
              ),
            ),

            const SizedBox(height: 20),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cakes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 250,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
              ),
              itemBuilder: (context, i) => cakeCard(cakes[i]),
            ),
          ],
        ),
      ),

      // ---------------- BOTTOM NAVIGATION ----------------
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
              Icons.cake,
              "Cake",
              true, // Active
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

  // ---------------- CATEGORY BUTTONS ----------------
  Widget categoryButton(String title) {
    bool isSelected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        if (title == "Food") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodPage()));
          return;
        }
        if (title == "Snack") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SnackPage()));
          return;
        }
        if (title == "Drink") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const DrinkPage()));
          return;
        }
        
        if (title == "Cake") {
          return; // Stay here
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

  // ---------------- CAKE CARD ----------------
  Widget cakeCard(Map<String, dynamic> c) {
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
              c["price"],
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              c["image"],
              height: 90,
              width: 90,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            c["name"],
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

  // ---------------- NAV BUTTON WIDGET ----------------
  Widget navButton(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    Function onTap,
  ) {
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
