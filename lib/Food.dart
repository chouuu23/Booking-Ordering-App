import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'cart_model.dart';
import 'cart_provider.dart';
import 'Search.dart';
import 'ProductDetails.dart';
import 'profile_screen.dart';
import 'home_screen.dart';
import 'api_config.dart';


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
  final url = Uri.parse("${ApiConfig.baseUrl}/products/");

  final res = await http.get(url);

  if (res.statusCode == 200) {
    final List data = jsonDecode(res.body);
    return data.map((x) => ProductItem.fromJson(x)).toList();
  } else {
    throw Exception("Failed to load products");
  }
}

// =======================================================
//                 FOOD PAGE
// =======================================================

class FoodPage extends StatefulWidget {
  final String category;
  final bool isAddMore;
  final List<CartItem> existingFoods;

  const FoodPage({
    super.key,
    this.category = "All",
    this.isAddMore = false,
    this.existingFoods = const [],
  });

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  late Future<List<ProductItem>> futureProducts;

  final List<Map<String, dynamic>> categories = [
    {"id": 0, "name": "All"},
    {"id": 1, "name": "Food"},
    {"id": 2, "name": "Snack"},
    {"id": 3, "name": "Cake"},
    {"id": 4, "name": "Drink"},
  ];

  int selectedCategoryIndex = 0;
  bool _restoredCart = false; // ✅ PREVENT DUPLICATE RESTORE

  @override
void initState() {
  super.initState();

  futureProducts = fetchProducts();
  _applyInitialCategory();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (widget.isAddMore &&
        widget.existingFoods.isNotEmpty &&
        !_restoredCart) {
      final cart = context.read<CartProvider>();

      for (final item in widget.existingFoods) {
        cart.addItem(
          CartItem(
            id: item.id,
            productId: item.productId,
            name: item.name,
            price: item.price,
            quantity: item.quantity,
            img: item.img,
          ),
        );
      }

      _restoredCart = true;
    }
  });
}

  void _applyInitialCategory() {
    final index = categories.indexWhere(
      (c) =>
          c["name"].toString().toLowerCase() ==
          widget.category.toLowerCase(),
    );
    selectedCategoryIndex = index != -1 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.background,

      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Menu",
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),

      bottomNavigationBar: _bottomNav(context, colors),

      body: FutureBuilder<List<ProductItem>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<ProductItem> products = snapshot.data!;
          int categoryId = categories[selectedCategoryIndex]["id"];

          if (categoryId != 0) {
            products =
                products.where((p) => p.categoryId == categoryId).toList();
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 15),

                // ================= CATEGORY FILTER =================
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final selected = index == selectedCategoryIndex;

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(categories[index]["name"]),
                          selected: selected,
                          selectedColor: colors.primary,
                          backgroundColor: colors.surface,
                          labelStyle: TextStyle(
                            color: selected
                                ? colors.onPrimary
                                : colors.onSurface,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.normal,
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

                // ================= PRODUCT GRID =================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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

  // ================= BOTTOM NAV =================

  Widget _bottomNav(BuildContext context, ColorScheme colors) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          navButton(context, Icons.home, "Home", false, colors, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }),

          navButton(context, Icons.fastfood, "Food", true, colors, () {}),

          navButton(context, Icons.search, "Search", false, colors, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            );
          }),

          navButton(context, Icons.person, "Account", false, colors, () {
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
//                 PRODUCT CARD
// =======================================================

class ProductGridCard extends StatelessWidget {
  final ProductItem item;

  const ProductGridCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Text(
              "\$${item.price}",
              style: TextStyle(
                color: colors.error,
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
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: 120,
            height: 36,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailPage(item: item),
                  ),
                );
              },
              child: const Text("Order Now"),
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
//                 NAV BUTTON
// =======================================================

Widget navButton(
  BuildContext context,
  IconData icon,
  String label,
  bool active,
  ColorScheme colors,
  VoidCallback onTap,
) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 28,
          color: active ? colors.onPrimary : colors.onPrimary.withOpacity(0.7),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: active
                ? colors.onPrimary
                : colors.onPrimary.withOpacity(0.7),
          ),
        ),
      ],
    ),
  );
}
