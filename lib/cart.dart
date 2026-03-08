import 'package:flutter/material.dart';
import 'cart_api_service.dart';
import 'cart_model.dart';
import 'booking_screen.dart';
import 'location_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<CartItem>> _cartFuture;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    _cartFuture = CartApiService.fetchCart();
  }

  Future<void> _reload() async {
    setState(() {
      _loadCart();
    });
  }

  // ================= ORDER TYPE DIALOG =================
  void _showOrderTypeDialog(List<CartItem> items, double total) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Choose Order Type",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "How would you like to place your order?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            // 🛒 ORDER ONLINE
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocationPage(
                      foodList: List<CartItem>.from(items), // ✅ PASS FOOD
                      totalAmount: total,                  // ✅ PASS TOTAL
                    ),
                  ),
                );
              },
              child: const Text("Order Online"),
            ),

            // 📅 BOOKING
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingScreen(),
                  ),
                );
              },
              child: const Text("Booking"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        title: const Text("Your Cart"),
        leading: const BackButton(),
      ),
      body: FutureBuilder<List<CartItem>>(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: theme.textTheme.bodyMedium,
              ),
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return Center(
              child: Text(
                "Your cart is empty",
                style: theme.textTheme.titleMedium,
              ),
            );
          }

          final total = items.fold<double>(
            0,
            (sum, item) => sum + item.price * item.quantity,
          );

          return Column(
            children: [
              // ================= CART ITEMS =================
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) =>
                      _cartItem(items[i], colors, theme),
                ),
              ),

              // ================= TOTAL =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total:", style: theme.textTheme.titleMedium),
                    Text(
                      "\$${total.toStringAsFixed(2)}",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // ================= PLACE ORDER =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () =>
                        _showOrderTypeDialog(items, total), // ✅ FIX
                    child: const Text(
                      "Place Order",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= CART ITEM =================
  Widget _cartItem(CartItem item, ColorScheme colors, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Image.network(
            item.img,
            width: 55,
            height: 55,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.image_not_supported),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text("\$${item.price}",
                    style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Row(
            children: [
              _qtyButton(Icons.remove, colors, () async {
                try {
                  if (item.quantity > 1) {
                    await CartApiService.updateCart(
                      cartId: item.id,
                      quantity: item.quantity - 1,
                    );
                  } else {
                    await CartApiService.updateCart(
                      cartId: item.id,
                      quantity: 0,
                    );
                  }
                  await _reload();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  item.quantity.toString(),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _qtyButton(Icons.add, colors, () async {
                await CartApiService.addToCart(
                  productId: item.productId,
                  quantity: 1,
                );
                await _reload();
              }),
            ],
          ),
        ],
      ),
    );
  }

  // ================= QTY BUTTON =================
  Widget _qtyButton(
      IconData icon, ColorScheme colors, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.outline.withOpacity(0.2),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
