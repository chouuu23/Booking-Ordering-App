import 'package:flutter/material.dart';
import 'Food.dart';
import 'home_screen.dart';
import 'Cake.dart';   // <-- ADD THIS
import 'Snack.dart';
import 'profile_screen.dart';

class DrinkPage extends StatefulWidget {
  const DrinkPage({super.key});

  @override
  State<DrinkPage> createState() => _DrinkPageState();
}

class _DrinkPageState extends State<DrinkPage> {
  String selectedCategory = "Drink";

  final List<Map<String, dynamic>> drinks = [
    {"name": "Passion", "price": "\$2.00", "image": "assets/images/drink1.jpg"},
    {"name": "Strawberry", "price": "\$2.56", "image": "assets/images/drink2.jpg"},
    {"name": "Latte", "price": "\$2.50", "image": "assets/images/drink3.jpg"},
    {"name": "Milk Tea", "price": "\$2.89", "image": "assets/images/drink4.jpg"},
    {"name": "Matcha", "price": "\$1.50", "image": "assets/images/drink5.jpg"},
    {"name": "Lime Juice", "price": "\$0.99", "image": "assets/images/drink6.jpg"},

    // repeated for demo
    {"name": "Passion", "price": "\$2.00", "image": "assets/images/drink3.jpg"},
    {"name": "Strawberry", "price": "\$2.56", "image": "assets/images/drink2.jpg"},
    {"name": "Latte", "price": "\$2.50", "image": "assets/images/drink3.jpg"},
    {"name": "Milk Tea", "price": "\$2.89", "image": "assets/images/drink4.jpg"},
    {"name": "Matcha", "price": "\$1.50", "image": "assets/images/drink5.jpg"},
    {"name": "Lime Juice", "price": "\$0.99", "image": "assets/images/drink6.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ---------------- TOP BAR ----------------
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
            // ---------------- CATEGORY ROW ----------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                
                categoryButton("Food"),
                categoryButton("Snack"),
                categoryButton("Drink"),
                categoryButton("Cake"),  // <-- NEW CATEGORY
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              "Menu",
              style: TextStyle(
                fontSize: 26,
                color: Color(0xFFDC6B2F),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ---------------- DRINK GRID ----------------
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: drinks.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 250,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),
              itemBuilder: (context, i) => drinkCard(drinks[i]),
            ),
          ],
        ),
      ),

      // ---------------- BOTTOM NAV ----------------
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
              Icons.local_drink,
              "Drink",
              true, // active
              () {},
            ),

            navButton(context, Icons.person, "Account", false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------- CATEGORY BUTTON LOGIC ----------------
  Widget categoryButton(String title) {
    bool isSelected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        // Go to Food Page
        if (title == "Food") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FoodPage()),
          );
          return;
        }
          if (title == "Snack") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SnackPage()),
            );
            return;
        }
        // Stay on Drink Page
        if (title == "Drink") {
          setState(() => selectedCategory = "Drink");
          return;
        }
        // Go to Cake Page
        if (title == "Cake") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CakePage()),
          );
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

  // ---------------- DRINK CARD ----------------
  Widget drinkCard(Map<String, dynamic> drink) {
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
              drink["price"],
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              drink["image"],
              height: 90,
              width: 90,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            drink["name"],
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

  // ---------------- NAV BUTTON ----------------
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
          Icon(
            icon,
            size: 28,
            color: active ? Colors.white : Colors.black54,
          ),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
