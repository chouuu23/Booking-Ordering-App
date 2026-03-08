import 'package:flutter/material.dart';
import 'cart_api_service.dart';
import 'cart_model.dart';
import 'user_session.dart';

class SavedCartPage extends StatelessWidget {
  const SavedCartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔐 Require login (JWT)
    if (!UserSession.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text("Saved Cart")),
        body: const Center(
          child: Text("Please login to view saved cart"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saved Cart"),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<List<CartItem>>(
        future: CartApiService.fetchCart(), // ✅ JWT-based
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
              ),
            );
          }

          final items = snapshot.data ?? [];

          // 📭 Empty
          if (items.isEmpty) {
            return const Center(child: Text("No saved items"));
          }

          // 📦 Cart list
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: item.img.isNotEmpty
                      ? Image.network(
                          item.img,
                          width: 50,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.fastfood),
                        )
                      : const Icon(Icons.fastfood),
                  title: Text(item.name),
                  subtitle: Text("Qty: ${item.quantity}"),
                  trailing: Text(
                    "\$${item.price.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
