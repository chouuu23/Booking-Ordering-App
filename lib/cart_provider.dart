import 'package:flutter/material.dart';
import 'cart_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.price * item.quantity);

  void addItem(CartItem item) {
  final index = _items.indexWhere(
    (i) => i.productId == item.productId,
  );

  if (index >= 0) {
    _items[index].quantity += item.quantity;
  } else {
    _items.add(item);
  }

  notifyListeners();
}


  void clear() {
    _items.clear();
    notifyListeners();
  }
}
