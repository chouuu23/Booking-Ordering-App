import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cart_api_service.dart';

/// ================= CART ITEM MODEL =================
class CartItem {
  final int id;
  final int productId;
  final String name;
  final double price;
  int quantity;
  final String img;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.img,
  });

  /// SAVE TO LOCAL STORAGE
  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'name': name,
        'price': price,
        'quantity': quantity,
        'img': img,
      };

  /// LOAD FROM API OR LOCAL STORAGE
  factory CartItem.fromJson(Map<String, dynamic> json) {
    // FROM API
    if (json.containsKey("product")) {
      final product = json["product"];
      return CartItem(
        id: json["id"],
        productId: product["id"],
        name: product["name"],
        price: double.parse(product["price"].toString()),
        quantity: json["quantity"],
        img: product["image"] ?? "",
      );
    }

    // FROM LOCAL STORAGE
    return CartItem(
      id: json["id"],
      productId: json["productId"] ?? json["id"],
      name: json["name"],
      price: double.parse(json["price"].toString()),
      quantity: json["quantity"],
      img: json["img"] ?? "",
    );
  }
}

/// ================= CART SERVICE =================
class CartService extends ChangeNotifier {
  List<CartItem> _items = [];

  /// PUBLIC ITEMS
  List<CartItem> get items => _items;

  /// 🔥 FIX #1 — SUBTOTAL (THIS WAS MISSING)
  double get totalPrice {
    return _items.fold(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
  }

  /// OPTIONAL — total quantity
  int get totalQuantity {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  // ================= LOAD FROM BACKEND =================
  Future<void> loadCartFromApi() async {
    _items = await CartApiService.fetchCart();
    notifyListeners();
  }

  // ================= LOAD CART (LOCAL) =================
  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('cart_items');

    if (stored != null) {
      _items =
          stored.map((e) => CartItem.fromJson(jsonDecode(e))).toList();
      notifyListeners();
    }
  }

  // ================= SAVE CART =================
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _items.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('cart_items', data);
  }

  // ================= CART ACTIONS =================
  void addItem(CartItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(item);
    }

    _saveCart();
    notifyListeners();
  }

  void decreaseItem(int id) {
    final index = _items.indexWhere((i) => i.id == id);

    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }

      _saveCart();
      notifyListeners();
    }
  }

  void removeItem(int id) {
    _items.removeWhere((item) => item.id == id);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  /// OPTIONAL
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
