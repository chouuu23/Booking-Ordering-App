import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'banner_model.dart';
import 'Food.dart';
import 'Search.dart';
import 'cart.dart';
import 'Navigation.dart';
import 'ProductDetails.dart';
import 'profile_screen.dart';
import 'favorite_page.dart';
import 'user_info_screen.dart';
import 'cart_model.dart';
import 'table_model.dart';
import 'booking_model.dart';
import 'api_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BannerModel> banners = [];
  bool isLoadingBanners = true; // ✅ FIX 1
  BookingModel? _lastBooking;

  final List<Map<String, dynamic>> bestFoods = const [
    {
      "id": 1,
      "name": "Chicken Fries",
      "price": 20,
      "discount": "40% off",
      "image": "https://lychou19.pythonanywhere.com/media/products/donat.jpg",
      "description": "Delicious food made just for you.",
      "rating": 4.5,
      "categoryId": 1,
    },
    {
      "id": 2,
      "name": "Stack Meat",
      "price": 15,
      "discount": "40% off",
      "image": "https://lychou19.pythonanywhere.com/media/products/food6.jpg",
      "description": "Juicy grilled meat.",
      "rating": 4.3,
      "categoryId": 1,
    },
    {
      "id": 1,
      "name": "Chicken Fries",
      "price": 20,
      "discount": "40% off",
      "image": "https://lychou19.pythonanywhere.com/media/products/food7.jpg",
      "description": "Delicious food made just for you.",
      "rating": 4.5,
      "categoryId": 1,
    },
    {
      "id": 2,
      "name": "Stack Meat",
      "price": 15,
      "discount": "40% off",
      "image": "https://lychou19.pythonanywhere.com/media/products/food8.jpg",
      "description": "Juicy grilled meat.",
      "rating": 4.3,
      "categoryId": 1,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadBanners();
    _loadLastBooking();
  }

  // ================= LOAD BANNERS =================
  Future<void> loadBanners() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/banners/"),
      headers: {
        if (token != null) "Authorization": "Token $token", // ✅ FIX 2
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        banners = data.map((e) => BannerModel.fromJson(e)).toList();
        isLoadingBanners = false;
      });
    } else {
      setState(() => isLoadingBanners = false);
    }
  }

  Future<void> _loadLastBooking() async {
    final prefs = await SharedPreferences.getInstance();
    final bookingJson = prefs.getString("booking_data");

    if (bookingJson != null) {
      setState(() {
        _lastBooking = BookingModel.fromJson(jsonDecode(bookingJson));
      });
    }
  }


  // ================= OPEN BOOKING =================
  Future<void> _openBooking(BuildContext context) async {
  if (_lastBooking == null) return;

  final booking = _lastBooking!;

  final foodList = booking.items.map((e) {
    return CartItem(
      id: 0,
      productId: 0,
      name: e["name"],
      price: double.parse(e["price"].toString()),
      quantity: e["qty"],
      img: "",
    );
  }).toList();

  final selectedTables = booking.table
      .split(",")
      .map(
        (t) => SelectedTable(
          id: int.parse(t.replaceAll(RegExp(r'[^0-9]'), '')),
          seats: booking.guests,
        ),
      )
      .toList();

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => UserInfoScreen(
        guests: booking.guests,
        date: booking.date,
        time: booking.time,
        selectedTables: selectedTables,
        foodList: foodList,
        totalAmount: booking.total,
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),

      // ================= BOTTOM NAV =================
      bottomNavigationBar: Container(
        height: 72,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            navButton(context, Icons.home, "Home", true, () {}),
            navButton(context, Icons.fastfood, "Food", false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FoodPage()),
              );
            }),
            navButton(context, Icons.search, "Search", false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
            }),
            navButton(context, Icons.person, "Account", false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              );
            }),
          ],
        ),
      ),

      // ================= BODY =================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // ================= TOP BAR =================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: Icon(Icons.menu, size: 30, color: colors.onSurface),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        "MOJI FOOD",
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Delivery For Customer",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.favorite_border,
                          color: Theme.of(context).iconTheme.color,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FavoritePage(),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.event_available,
                          color: colors.onSurface,
                        ),
                        onPressed: () {
                          if (_lastBooking == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("No active booking found"),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }

                          _openBooking(context);
                        },
                      ),

                      IconButton(
                        icon: Icon(
                          Icons.shopping_cart_outlined,
                          color: colors.onSurface,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartPage()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ================= BANNERS =================
              SizedBox(
                height: 180, // ✅ FIX 3 (layout preserved)
                child: isLoadingBanners
                    ? const Center(child: CircularProgressIndicator())
                    : CarouselSlider(
                        items: banners
                            .map(
                              (b) => ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  b.image ?? '', // ✅ FIX 4
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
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
              ),

              const SizedBox(height: 30),

              Text("Categories", style: theme.textTheme.titleMedium),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  categoryItem(Icons.restaurant_menu, "Food", colors, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FoodPage(category: "Food"),
                      ),
                    );
                  }),
                  categoryItem(Icons.local_drink, "Drink", colors, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FoodPage(category: "Drink"),
                      ),
                    );
                  }),
                  categoryItem(Icons.cake, "Cake", colors, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FoodPage(category: "Cake"),
                      ),
                    );
                  }),
                  categoryItem(Icons.fastfood, "Snack", colors, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FoodPage(category: "Snack"),
                      ),
                    );
                  }),
                ],
              ),

              const SizedBox(height: 30),

              Text("Best Selling Food", style: theme.textTheme.titleMedium),
              const SizedBox(height: 15),

              SizedBox(
                height: 300,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bestFoods.length,
                  itemBuilder: (_, i) =>
                      foodCard(bestFoods[i], colors, context),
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

  // ================= HELPERS =================
  Widget navButton(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: colors.onPrimary),
          Text(label, style: TextStyle(fontSize: 12, color: colors.onPrimary)),
        ],
      ),
    );
  }

  Widget categoryItem(
    IconData icon,
    String title,
    ColorScheme colors,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: colors.primary),
            const SizedBox(height: 6),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget foodCard(
    Map<String, dynamic> f,
    ColorScheme colors,
    BuildContext context,
  ) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth * 0.42,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              f["image"],
              height: screenWidth * 0.25,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 60),
            ),
          ),
          const SizedBox(height: 10),
          Text(f["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
          Text("\$${f["price"]}"),
          Text(f["discount"], style: TextStyle(color: colors.error)),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailPage(
                    item: ProductItem(
                      productId: f["id"],
                      name: f["name"],
                      price: (f["price"] as num).toDouble(), // ✅ FIX 5
                      image: f["image"],
                      description: f["description"],
                      rating: f["rating"],
                      isPopular: true,
                      categoryId: f["categoryId"],
                    ),
                  ),
                ),
              );
            },
            child: const Text("Order Now"),
          ),
        ],
      ),
    );
  }
}
