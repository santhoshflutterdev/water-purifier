import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_image.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductProvider>().getById(productId);
    final auth = context.watch<AuthProvider>();
    final cart = context.read<CartProvider>();
    final isDealer = auth.currentUser?.isApprovedDealer == true;
    final theme = Theme.of(context);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: const Center(child: Text('Product not found')),
      );
    }

    final displayPrice = isDealer ? product.dealerPrice : product.price;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          IconButton(
            onPressed: () => context.push('/cart'),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 280,
            child: product.imageUrls.isNotEmpty
                ? PageView.builder(
                    itemCount: product.imageUrls.length,
                    itemBuilder: (context, index) {
                      final url = product.imageUrls[index];
                      ImageProvider provider;
                      if (url.startsWith('data:image') && url.contains(',')) {
                        provider = MemoryImage(
                          base64Decode(url.substring(url.indexOf(',') + 1)),
                        );
                      } else {
                        provider = CachedNetworkImageProvider(url);
                      }
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(backgroundColor: Colors.black),
                              body: PhotoView(imageProvider: provider),
                            ),
                          ),
                        ),
                        child: ProductImageWidget(
                          imageUrl: url,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  )
                : Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.water_drop_outlined, size: 72),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(label: Text(product.categoryName)),
                    const SizedBox(width: 8),
                    Text(
                      'SKU: ${product.sku}',
                      style: theme.textTheme.labelMedium,
                    ),
                    const Spacer(),
                    Icon(Icons.star_rounded,
                        color: Colors.amber.shade700, size: 20),
                    Text(
                      ' ${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.currency(displayPrice),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (product.mrp > displayPrice)
                      Text(
                        Formatters.currency(product.mrp),
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (isDealer) ...[
                      const SizedBox(width: 10),
                      const Chip(
                        label: Text('Dealer Price'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.isInStock
                      ? 'In Stock (${product.stock} units available)'
                      : 'Currently Out of Stock',
                  style: TextStyle(
                    color: product.isInStock ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(product.description, style: theme.textTheme.bodyMedium),
                if (product.specifications.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Technical Specifications',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: product.specifications.entries.map((e) {
                        return ListTile(
                          dense: true,
                          title: Text(e.key),
                          trailing: Text(
                            e.value,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.isInStock
                      ? () {
                          cart.addItem(product, useDealerPrice: isDealer);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: product.isInStock
                      ? () {
                          cart.addItem(product, useDealerPrice: isDealer);
                          context.push('/checkout');
                        }
                      : null,
                  child: const Text('Buy Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
