import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Register.dart';
import 'cart_api_service.dart';
import 'booking_screen.dart';
import 'Food.dart'; // ProductItem
import 'favorite_provider.dart';
import 'auth_provider.dart'; // ✅ ADDED

class ProductDetailPage extends StatefulWidget {
  final ProductItem item;

  const ProductDetailPage({
    super.key,
    required this.item,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;
  bool _loading = false;

  // ================= ADD TO CART =================
  Future<void> _addToCart({
    bool goToBooking = false,
    required bool isGuest,
  }) async {
    if (isGuest) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const RegisterPage(),
    ),
  );
  return;
}


    if (_loading) return;
    setState(() => _loading = true);

    try {
      await CartApiService.addToCart(
        productId: widget.item.productId,
        quantity: quantity,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to cart")),
      );

      if (goToBooking) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BookingScreen(),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favoriteProvider = context.watch<FavoriteProvider>();
    final auth = context.watch<AuthProvider>(); // ✅ ADDED
    final bool isGuest = !auth.isLoggedIn;

    final bool isFav =
        favoriteProvider.isFavorite(widget.item.productId);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: theme.iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // ❤️ FAVORITE
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
              size: 30,
            ),
            onPressed: () async {
              if (isGuest) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please login to use favorites"),
                  ),
                );
                return;
              }

              final wasFav = isFav;
              await favoriteProvider.toggleFavorite(widget.item);

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    wasFav
                        ? "Removed from Favorites"
                        : "Added to Favorites",
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),

          // 🛒 CART
          IconButton(
            icon: Icon(
              Icons.shopping_cart_outlined,
              color: theme.iconTheme.color,
            ),
            onPressed: _loading
                ? null
                : () => _addToCart(
                      goToBooking: false,
                      isGuest: isGuest,
                    ),
          ),
        ],
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.item.image,
                  height: 230,
                  width: 230,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 120),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // NAME
            Text(
              widget.item.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // PRICE
            Text(
              "\$${widget.item.price}",
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            // RATING
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 20),
                const SizedBox(width: 4),
                Text(
                  widget.item.rating.toString(),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // DESCRIPTION
            Text(
              widget.item.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
              ),
            ),

            const SizedBox(height: 25),

            // QUANTITY
            Text(
              "Quantity",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 26),
                  onPressed: () {
                    if (quantity > 1) {
                      setState(() => quantity--);
                    }
                  },
                ),
                Text(
                  quantity.toString(),
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 26),
                  onPressed: () {
                    setState(() => quantity++);
                  },
                ),
              ],
            ),

            const Spacer(),

            // ORDER NOW
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading
                    ? null
                    : () => _addToCart(
                          goToBooking: true,
                          isGuest: isGuest,
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Order Now",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
