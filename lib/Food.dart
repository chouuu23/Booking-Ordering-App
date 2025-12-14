import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'Search.dart';
import 'ProductDetails.dart';
import 'profile_screen.dart';
import 'home_screen.dart';

// =======================================================
//                 PRODUCT MODEL
// =======================================================

class ProductItem {
  final int productId;
  final int? categoryId;
  final String name;
  final double price;
  final String image;
  final String description;
  final double rating;
  final bool isPopular;

  ProductItem({
    required this.productId,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.rating,
    required this.isPopular,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      productId: json['productId'],
      categoryId: json['category'] is int ? json['category'] : null,
      name: json['name'],
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      image: json['image'] ?? "",
      description: json['description'] ?? "",
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      isPopular: json['isPopular'] == true || json['isPopular'] == "true",
    );
  }
}

// =======================================================
//                 FETCH PRODUCTS API
// =======================================================

Future<List<ProductItem>> fetchProducts() async {
  final url = Uri.parse("http://127.0.0.1:8000/api/products/");
  final res = await http.get(url);

  if (res.statusCode == 200) {
    final List data = jsonDecode(res.body);
    return data.map((x) => ProductItem.fromJson(x)).toList();
  } else {
    throw Exception("Failed to load products");
  }
}

// =======================================================
//                 FOOD PAGE SCREEN
// =======================================================

class FoodPage extends StatefulWidget {
  final String category;

  const FoodPage({super.key, this.category = "All"});

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  late Future<List<ProductItem>> futureProducts;

  final List<Map<String, dynamic>> categories = [
    {"id": 0, "name": "All"},
    {"id": 1, "name": "Food"},
    {"id": 2, "name": "Snack"},
    {"id": 3, "name": "Drink"},
    {"id": 4, "name": "Cake"},
  ];

  int selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    futureProducts = fetchProducts();
    _applyInitialCategory();
  }

  void _applyInitialCategory() {
    final index = categories.indexWhere(
        (c) => c["name"].toString().toLowerCase() == widget.category.toLowerCase());
    selectedCategoryIndex = index != -1 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Menu",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),

      bottomNavigationBar: _bottomNav(context),

      body: FutureBuilder<List<ProductItem>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<ProductItem> products = snapshot.data!;

          int categoryId = categories[selectedCategoryIndex]["id"];

          if (categoryId != 0) {
            products = products.where((p) => p.categoryId == categoryId).toList();
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 15),

                // CATEGORY FILTER
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      bool selected = index == selectedCategoryIndex;

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(categories[index]["name"]),
                          selected: selected,
                          selectedColor: Colors.orange,
                          backgroundColor: Colors.grey.shade300,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setState(() => selectedCategoryIndex = index);
                          },
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // PRODUCT GRID
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 250,
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                    ),
                    itemBuilder: (context, i) =>
                        ProductGridCard(item: products[i]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =======================================================
  //     SHARED BOTTOM NAVIGATION BAR (NO DUPLICATE METHOD)
  // =======================================================

  Widget _bottomNav(BuildContext context) {
    return Container(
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
          navButton(context, Icons.home, "Home", false, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }),

          navButton(context, Icons.fastfood, "Food", true, () {}),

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
    );
  }
}

// =======================================================
//                 PRODUCT CARD WIDGET
// =======================================================

class ProductGridCard extends StatelessWidget {
  final ProductItem item;

  const ProductGridCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Text(
              "\$${item.price}",
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.image,
              height: 80,
              width: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 60),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            item.name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: 120,
            height: 36,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailPage(item: item),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text("Order Now", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
//     SHARED NAV BUTTON WIDGET (GLOBAL REUSABLE)
// =======================================================

Widget navButton(
  BuildContext context,
  IconData icon,
  String label,
  bool active,
  VoidCallback onTap,
) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: active ? Colors.white : Colors.black54,
          size: 28,
        ),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}
