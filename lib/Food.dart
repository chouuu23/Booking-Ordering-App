import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
//                 FETCH API SERVICE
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
//                 MAIN PRODUCT SCREEN
// =======================================================

class FoodPage extends StatefulWidget {
  const FoodPage({super.key});

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  late Future<List<ProductItem>> futureProducts;

  // CATEGORY TABS (must match your Django Category IDs)
  List<Map<String, dynamic>> categories = [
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
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<List<ProductItem>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<ProductItem> products = snapshot.data!;

          // FILTER BY CATEGORY ID
          if (selectedCategoryIndex != 0) {
            int catId = categories[selectedCategoryIndex]["id"];
            products = products.where((p) => p.categoryId == catId).toList();
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 15),

                // CATEGORY SELECTION ROW
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      bool selected = selectedCategoryIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ChoiceChip(
                          label: Text(categories[index]["name"]),
                          selected: selected,
                          selectedColor: Colors.orange,
                          backgroundColor: Colors.grey.shade200,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setState(() {
                              selectedCategoryIndex = index;
                            });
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

          // IMAGE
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

          // NAME
          Text(
            item.name,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          // ORDER BUTTON
          SizedBox(
            width: 120,
            height: 36,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Order Now",
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
