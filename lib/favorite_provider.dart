import 'package:flutter/material.dart';
import 'favorite_service.dart';
import 'Food.dart'; // ProductItem

// ================= FAVORITE MODEL =================
class FavoriteItem {
  final int id; // favorite id
  final ProductItem product;

  FavoriteItem({
    required this.id,
    required this.product,
  });

  // ✅ SAFE PARSER (FIXES NULL CRASH)
  static FavoriteItem? fromJsonSafe(Map<String, dynamic> json) {
    final productJson = json["product"];

    // Backend may return product = null → ignore it safely
    if (productJson == null) return null;

    return FavoriteItem(
      id: json["id"],
      product: ProductItem.fromJson(productJson),
    );
  }
}

// ================= PROVIDER =================
class FavoriteProvider extends ChangeNotifier {
  final FavoriteService _service = FavoriteService();

  List<FavoriteItem> favorites = [];
  bool isLoading = false;

  // ================= LOAD FAVORITES =================
  Future<void> loadFavorites() async {
    isLoading = true;
    notifyListeners();

    final data = await _service.fetchFavorites();

    favorites = data
        .map((e) => FavoriteItem.fromJsonSafe(e))
        .whereType<FavoriteItem>() // 🔥 removes null safely
        .toList();

    isLoading = false;
    notifyListeners();
  }

  // ================= TOGGLE FAVORITE =================
  Future<void> toggleFavorite(ProductItem product) async {
    final index =
        favorites.indexWhere((f) => f.product.productId == product.productId);

    // REMOVE
    if (index != -1) {
      await _service.removeFavorite(favorites[index].id);
      favorites.removeAt(index);
    }
    // ADD
    else {
      await _service.addFavorite(product.productId);
      await loadFavorites(); // reload to get favorite id
    }

    notifyListeners();
  }

  bool isFavorite(int productId) {
    return favorites.any((f) => f.product.productId == productId);
  }
}
