import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/shimmer_loading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final auth = context.watch<AuthProvider>();
    final cart = context.read<CartProvider>();
    final isDealer = auth.currentUser?.isApprovedDealer == true;
    final theme = Theme.of(context);

    final banners = [
      (
        title: 'RO + UV + Alkaline Purifiers',
        subtitle: 'Up to 25% off + Free Installation & TDS Check',
        colors: [const Color(0xFF0284C7), const Color(0xFF0D9488)],
      ),
      (
        title: 'Annual Maintenance (AMC)',
        subtitle: 'Genuine sediment, carbon & RO membrane replacements',
        colors: [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
      ),
      (
        title: 'Commercial RO Plants',
        subtitle: '25 LPH to 1000 LPH solutions for offices & schools',
        colors: [const Color(0xFF0F766E), const Color(0xFF059669)],
      ),
    ];

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SizedBox(height: 12),
          CarouselSlider(
            options: CarouselOptions(
              height: 155,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 0.9,
            ),
            items: banners.map((b) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(colors: b.colors),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      b.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/products'),
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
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
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.build_rounded, color: Colors.white),
                ),
                title: const Text(
                  'Need Installation or Filter Service?',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Book a certified AquaPure technician at your doorstep',
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => context.push('/book-service'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Featured Purifiers',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (products.isLoading)
            const ShimmerProductGrid()
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.filteredProducts.take(10).length,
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
        ],
      ),
    );
  }
}
