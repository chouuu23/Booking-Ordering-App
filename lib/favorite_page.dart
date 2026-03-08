import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'favorite_provider.dart';
import 'ProductDetails.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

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
        title: const Text("Your Favorites"),
      ),

      body: SafeArea(
        child: Consumer<FavoriteProvider>(
          builder: (context, provider, _) {
            // ================= LOADING =================
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // ================= EMPTY =================
            if (provider.favorites.isEmpty) {
              return _empty(context);
            }

            // ================= LIST =================
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.favorites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 15),
              itemBuilder: (context, index) {
                final fav = provider.favorites[index];
                final product = fav.product;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(item: product),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // IMAGE
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            product.image,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image, size: 40),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // INFO
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "\$${product.price}",
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // DELETE
                        IconButton(
                          icon: Icon(Icons.delete, color: colors.error),
                          onPressed: () async {
                            await provider.toggleFavorite(product);

                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${product.name} removed"),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ================= EMPTY STATE =================
  Widget _empty(BuildContext context) {
    return Center(
      child: Text(
        "No favorites yet",
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
