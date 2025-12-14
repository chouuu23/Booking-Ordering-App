import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_model.dart';
import 'booking_screen.dart';
import 'favorite_service.dart';
import 'Food.dart';

class ProductDetailPage extends StatefulWidget {
  final ProductItem item;

  const ProductDetailPage({super.key, required this.item});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final isFav = FavoriteService.isFavorite(widget.item);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // -------- FAVORITE BUTTON --------
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
              size: 30,
            ),
            onPressed: () {
              setState(() {
                FavoriteService.toggleFavorite(widget.item);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    FavoriteService.isFavorite(widget.item)
                        ? "Added to Favorites"
                        : "Removed from Favorites",
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),

          // -------- CART BUTTON --------
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
            onPressed: () {
              Provider.of<CartService>(context, listen: false).addToCart(
                CartItem(
                  id: widget.item.productId,
                  name: widget.item.name,
                  img: widget.item.image,
                  price: widget.item.price,
                  quantity: quantity,
                ),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Added to cart")),
              );
            },
          ),
        ],
      ),

      // ------------------ BODY ------------------
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.item.image,
                  height: 230,
                  width: 230,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              widget.item.name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              "\$${widget.item.price}",
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w600, color: Colors.orange),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 20),
                const SizedBox(width: 4),
                Text(widget.item.rating.toString(),
                    style: const TextStyle(fontSize: 16)),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              widget.item.description,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),

            const SizedBox(height: 25),

            const Text(
              "Quantity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 26),
                  onPressed: () {
                    if (quantity > 1) setState(() => quantity--);
                  },
                ),
                Text(quantity.toString(),
                    style: const TextStyle(fontSize: 20)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 26),
                  onPressed: () => setState(() => quantity++),
                ),
              ],
            ),

            const Spacer(),

            // -------- ORDER NOW BUTTON --------
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Provider.of<CartService>(context, listen: false).addToCart(
                    CartItem(
                      id: widget.item.productId,
                      name: widget.item.name,
                      img: widget.item.image,
                      price: widget.item.price,
                      quantity: quantity,
                    ),
                  );

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BookingScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "Order Now",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
