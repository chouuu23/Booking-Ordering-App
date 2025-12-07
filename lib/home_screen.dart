import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'Food.dart';
import 'Drink.dart';
import 'Navigation.dart';
import 'Search.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> bestFoods = const [
    {
      "name": "Chicken Fries",
      "price": "\$20",
      "discount": "40% off",
      "image": "assets/images/chicken_fries.jpg",
    },
    {
      "name": "Stack Meat",
      "price": "\$15",
      "discount": "40% off",
      "image": "assets/images/stack_meat.jpg",
    },
    {
      "name": "King Burger",
      "price": "\$12",
      "discount": "50% off",
      "image": "assets/images/Burger.jpg",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Drawer
      drawer: const AppDrawer(),

      // -------------------- BOTTOM NAV --------------------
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
            navButton(context, Icons.home, "Home", true, () {}),

            navButton(context, Icons.fastfood, "Food", false, () {
              Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const FoodPage()));
            }),

            navButton(context, Icons.search, "Search", false, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchPage()));
            }),

            navButton(context, Icons.person, "Account", false, () {}),
          ],
        ),
      ),

      // -------------------- BODY --------------------
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // -------------------- TOP BAR --------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu, size: 30, color: Colors.black),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  Column(
                    children: const [
                      Text(
                        "MOJI FOOD",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDC6B2F)),
                      ),
                      Text(
                        "Delivery For Customer",
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.shopping_cart_outlined, size: 28),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // -------------------- CAROUSEL FULL WIDTH --------------------
              CarouselSlider(
                items: [
                  "assets/images/banner1.jpg",
                  "assets/images/banner2.jpg",
                  "assets/images/banner3.jpg"
                ].map((img) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        img,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }).toList(),
                options: CarouselOptions(
                  height: 180,
                  autoPlay: true,
                  enlargeCenterPage: false,
                  viewportFraction: 1.0, // Full width
                ),
              ),

              const SizedBox(height: 30),

              // -------------------- CATEGORIES --------------------
              const Text("Categories",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  categoryItem(Icons.restaurant_menu, "Food"),
                  categoryItem(Icons.local_drink, "Drink"),
                  categoryItem(Icons.cake, "Cake"),
                  categoryItem(Icons.fastfood, "Snack"),
                ],
              ),

              const SizedBox(height: 30),

              // -------------------- BEST SELLING --------------------
              const Text("Best Selling Food",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              SizedBox(
                height: 250,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bestFoods.length,
                  itemBuilder: (_, index) {
                    final f = bestFoods[index];
                    return foodCard(
                      f["name"],
                      f["price"],
                      f["discount"],
                      f["image"],
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 15),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- NAV BUTTON --------------------
  Widget navButton(context, IconData icon, String label, bool active, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: active ? Colors.white : Colors.black54),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: active ? Colors.white : Colors.black54)),
        ],
      ),
    );
  }

  // -------------------- CATEGORY ITEM --------------------
  Widget categoryItem(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8D6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: Colors.orange),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  // -------------------- FOOD CARD --------------------
  Widget foodCard(String name, String price, String discount, String img) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(img, height: 100, fit: BoxFit.cover),
          ),
          const SizedBox(height: 10),
          Text(name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          Text(price, style: const TextStyle(color: Colors.black54)),
          Text(discount, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 6),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Order Now"),
          ),
        ],
      ),
    );
  }
}
