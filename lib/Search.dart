import 'package:flutter/material.dart';

import 'Food.dart';
import 'home_screen.dart';
import 'ProductDetails.dart';
import 'profile_screen.dart';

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

  void applyFilter() {
    final keyword = searchController.text.toLowerCase();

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      bottomNavigationBar: _customBottomNav(context, colors),

      appBar: AppBar(
        title: const Text("Search"),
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
                color: colors.surfaceVariant,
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
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isActive ? colors.primary : colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color:
                              isActive ? colors.onPrimary : colors.onSurface,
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
                      ? Center(
                          child: Text(
                            "No products found",
                            style: theme.textTheme.titleMedium,
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return productCard(
                              filteredProducts[index],
                              colors,
                              theme,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PRODUCT CARD =================
  Widget productCard(
    ProductItem item,
    ColorScheme colors,
    ThemeData theme,
  ) {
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
          color: colors.surface,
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
                Text(item.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  "\$${item.price}",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= NAV ITEM =================
  Widget _navItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
    ColorScheme colors,
  ) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? colors.onPrimary : colors.onSurface,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _customBottomNav(BuildContext context, ColorScheme colors) {
    return Container(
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
          _navItem(Icons.home, "Home", false, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }, colors),
          _navItem(Icons.fastfood, "Food", false, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const FoodPage()),
            );
          }, colors),
          _navItem(Icons.search, "Search", true, () {}, colors),
          _navItem(Icons.person, "Account", false, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const UserProfileScreen(),
              ),
            );
          }, colors),
        ],
      ),
    );
  }
}
