import 'package:flutter/material.dart';
import 'Food.dart';
import 'ProductDetails.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();

  final List<String> categories = ["All", "Food", "Snack", "Drink", "Cake"];
  String selectedCategory = "All";

  List<ProductItem> allProducts = [];
  List<ProductItem> filteredProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // =============================
  // LOAD PRODUCTS
  // =============================
  Future<void> loadProducts() async {
    try {
      allProducts = await fetchProducts();
      filteredProducts = allProducts;
    } catch (e) {
      debugPrint("Load error: $e");
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  // =============================
  // FILTER LOGIC (SEARCH + CATEGORY)
  // =============================
  void applyFilter() {
  final keyword = searchController.text.toLowerCase();

  // Category ID → Name mapping
  final Map<int, String> categoryMap = {
    1: "Food",
    2: "Snack",
    3: "Drink",
    4: "Cake",
  };

  final results = allProducts.where((item) {
    final name = item.name.toLowerCase();
    final desc = item.description.toLowerCase();

    final itemCategory =
        categoryMap[item.categoryId]?.toLowerCase() ?? "";

    final matchSearch =
        name.contains(keyword) || desc.contains(keyword);

    final matchCategory = selectedCategory == "All"
        ? true
        : itemCategory == selectedCategory.toLowerCase();

    return matchSearch && matchCategory;
  }).toList();

  setState(() => filteredProducts = results);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text(
          "Search",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // SEARCH BAR
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (_) => applyFilter(),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: "Search for foods...",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // CATEGORY FILTER
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isActive = cat == selectedCategory;

                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedCategory = cat);
                      applyFilter();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.orange : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isActive ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // RESULTS
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredProducts.isEmpty
                      ? const Center(
                          child: Text(
                            "No products found",
                            style: TextStyle(
                                fontSize: 18, color: Colors.black45),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return productCard(filteredProducts[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================
  // PRODUCT CARD
  // =============================
  Widget productCard(ProductItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(item: item),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                item.image,
                height: 60,
                width: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "\$${item.price}",
                  style: const TextStyle(
                      fontSize: 16, color: Colors.orange),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
