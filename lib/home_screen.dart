import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;

import 'banner_model.dart';
import 'Food.dart';
import 'Drink.dart';
import 'Cake.dart';
import 'Snack.dart';
import 'Search.dart';
import 'cart.dart';
import 'Navigation.dart';
import 'ProductDetails.dart';
import 'profile_screen.dart';
import 'favorite_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BannerModel> banners = [];

  final List<Map<String, dynamic>> bestFoods = const [
    {
      "name": "Chicken Fries",
      "price": "20",
      "discount": "40% off",
      "image": "assets/images/chicken_fries.jpg",
    },
    {
      "name": "Stack Meat",
      "price": "15",
      "discount": "40% off",
      "image": "assets/images/stack_meat.jpg",
    },
    {
      "name": "King Burger",
      "price": "12",
      "discount": "50% off",
      "image": "assets/images/Burger.jpg",
    },
  ];

  @override
  void initState() {
    super.initState();
    loadBanners();
  }

  Future<void> loadBanners() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/banners/");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        banners = data.map((e) => BannerModel.fromJson(e)).toList();
      });
    } else {
      print("Failed to load banners: ${response.statusCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),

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
              Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodPage()));
            }),
            navButton(context, Icons.search, "Search", false, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPage()));
            }),
            navButton(context, Icons.person, "Account", false, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const UserProfileScreen()));
            })
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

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
                          color: Color(0xFFDC6B2F),
                        ),
                      ),
                      Text("Delivery For Customer",
                          style: TextStyle(color: Colors.orange, fontSize: 12)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.favorite_border, color: Colors.black),
                        onPressed: () {
                          Navigator.push(
                              context, MaterialPageRoute(builder: (_) => const FavoritePage()));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
                        onPressed: () {
                          Navigator.push(
                              context, MaterialPageRoute(builder: (_) => const CartPage()));
                        },
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 20),

              banners.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : CarouselSlider(
                      items: banners
                          .map(
                            (b) => ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                b.image,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image, size: 50),
                              ),
                            ),
                          )
                          .toList(),
                      options: CarouselOptions(
                        height: 180,
                        autoPlay: true,
                        viewportFraction: 1.0,
                      ),
                    ),

              const SizedBox(height: 30),

              const Text("Categories",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  categoryItem(Icons.restaurant_menu, "Food", () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FoodPage(category: "Food")));
                  }),
                  categoryItem(Icons.local_drink, "Drink", () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FoodPage(category: "Drink")));
                  }),
                  categoryItem(Icons.cake, "Cake", () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FoodPage(category: "Cake")));
                  }),
                  categoryItem(Icons.fastfood, "Snack", () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FoodPage(category: "Snack")));
                  }),
                ],
              ),

              const SizedBox(height: 30),

              const Text("Best Selling Food",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              SizedBox(
                height: 300,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bestFoods.length,
                  itemBuilder: (_, i) {
                    final f = bestFoods[i];
                    return foodCard(
                      f["name"],
                      f["price"],
                      f["discount"],
                      f["image"],
                      context,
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

  Widget navButton(BuildContext context, IconData icon, String label, bool active, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: active ? Colors.white : Colors.black54),
          Text(label,
              style: TextStyle(fontSize: 12, color: active ? Colors.white : Colors.black54)),
        ],
      ),
    );
  }

  Widget categoryItem(IconData icon, String title, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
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
      ),
    );
  }

  Widget foodCard(String name, String price, String discount, String img, BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth * 0.42,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:
                Image.asset(img, height: screenWidth * 0.25, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          Text("\$$price", style: const TextStyle(color: Colors.black54)),
          Text(discount, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailPage(
                    item: ProductItem(
                      productId: 0,
                      name: name,
                      price: double.parse(price),
                      image: img,
                      description: "Delicious food made just for you.",
                      rating: 4.5,
                      isPopular: true,
                      categoryId: 1,
                    ),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Order Now"),
          ),
        ],
      ),
    );
  }
}
