import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/shimmer_loading.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final auth = context.watch<AuthProvider>();
    final cart = context.read<CartProvider>();
    final isDealer = auth.currentUser?.isApprovedDealer == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Purifiers & Filters'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: products.setSortBy,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'newest', child: Text('Newest First')),
              PopupMenuItem(
                  value: 'price_low', child: Text('Price: Low to High')),
              PopupMenuItem(
                  value: 'price_high', child: Text('Price: High to Low')),
              PopupMenuItem(value: 'rating', child: Text('Top Rated')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SearchBar(
              hintText: 'Search RO, UV, Alkaline, Filters, SKU...',
              leading: const Icon(Icons.search),
              elevation: WidgetStateProperty.all(0),
              onChanged: products.setSearchQuery,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: products.categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return FilterChip(
                    selected: products.selectedCategoryId == 'all',
                    label: const Text('All'),
                    onSelected: (_) => products.selectCategory('all'),
                  );
                }
                final cat = products.categories[index - 1];
                return FilterChip(
                  selected: products.selectedCategoryId == cat.id,
                  label: Text(cat.name),
                  onSelected: (_) => products.selectCategory(cat.id),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: products.isLoading
                ? const ShimmerProductGrid()
                : products.filteredProducts.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No products found',
                        subtitle:
                            'Try clearing your search or selecting another category.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.68,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: products.filteredProducts.length,
                        itemBuilder: (context, i) {
                          final item = products.filteredProducts[i];
                          return ProductCard(
                            product: item,
                            showDealerPrice: isDealer,
                            onTap: () => context.push('/product/${item.id}'),
                            onAddToCart: () {
                              cart.addItem(item, useDealerPrice: isDealer);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${item.name} added to cart'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
