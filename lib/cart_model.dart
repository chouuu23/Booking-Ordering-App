import 'package:flutter/material.dart';

// ============================
// CART ITEM MODEL
// ============================
class CartItem {
  final int id;
  final String name;
  final String img;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.img,
    required this.price,
    this.quantity = 1,
  });
}

// ============================
// CART SERVICE (Singleton)
// ============================
class CartService extends ChangeNotifier {
  static final CartService instance = CartService._internal();
  CartService._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  // ============================
  // ADD TO CART
  // ============================
  void addToCart(CartItem item) {
    final index = _items.indexWhere((x) => x.id == item.id);

    if (index != -1) {
      _items[index].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  // ============================
  // UPDATE QUANTITY
  // ============================
  void updateQuantity(int id, int qty) {
    final index = _items.indexWhere((x) => x.id == id);
    if (index != -1) {
      _items[index].quantity = qty;
      notifyListeners();
    }
  }

  // ============================
  // REMOVE ITEM
  // ============================
  void removeFromCart(int id) {
    _items.removeWhere((x) => x.id == id);
    notifyListeners();
  }

  // ============================
  // CLEAR CART
  // ============================
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // ============================
  // TOTAL PRICE
  // ============================
  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }
}
