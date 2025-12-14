import 'Food.dart';   // Correct file where ProductItem is declared


class FavoriteService {
  static List<ProductItem> favorites = [];

  static bool isFavorite(ProductItem item) {
    return favorites.any((f) => f.productId == item.productId);
  }

  static void toggleFavorite(ProductItem item) {
    if (isFavorite(item)) {
      favorites.removeWhere((f) => f.productId == item.productId);
    } else {
      favorites.add(item);
    }
  }
}
