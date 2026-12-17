import 'dart:convert';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';
import '../../widgets/dialogs/confirm_dialog.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();
    final filtered = data.products.where((p) {
      final q = _search.trim().toLowerCase();
      return q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search products by name, SKU, or category...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: () => _openProductDialog(context, data, null),
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PaginatedDataTable(
            header: Text('Products (${filtered.length})'),
            rowsPerPage: 10,
            columns: const [
              DataColumn(label: Text('SKU')),
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Category')),
              DataColumn(label: Text('Retail Price')),
              DataColumn(label: Text('Dealer Price')),
              DataColumn(label: Text('Stock')),
              DataColumn(label: Text('Actions')),
            ],
            source: _ProductsDataSource(
              filtered,
              onEdit: (p) => _openProductDialog(context, data, p),
              onDelete: (p) async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Delete Product',
                  message: 'Delete "${p.name}" from Firestore?',
                  confirmLabel: 'Delete',
                  destructive: true,
                );
                if (ok) {
                  await data.repo.deleteProduct(p.id);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openProductDialog(
    BuildContext context,
    AdminDataProvider data,
    ProductModel? existing,
  ) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final priceCtrl =
        TextEditingController(text: existing?.price.toString() ?? '');
    final dealerCtrl =
        TextEditingController(text: existing?.dealerPrice.toString() ?? '');
    final mrpCtrl = TextEditingController(text: existing?.mrp.toString() ?? '');
    final stockCtrl =
        TextEditingController(text: existing?.stock.toString() ?? '25');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imageUrlsCtrl = TextEditingController(
      text: existing?.imageUrls.join(', ') ?? '',
    );
    bool isFeatured = existing?.isFeatured ?? false;
    bool isSaving = false;
    String catId = existing?.categoryId ??
        (data.categories.isNotEmpty ? data.categories.first.id : 'ro_purifiers');
    String catName = existing?.categoryName ??
        (data.categories.isNotEmpty
            ? data.categories.first.name
            : 'RO Purifiers');

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final previewUrl = imageUrlsCtrl.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .firstOrNull;

          return AlertDialog(
            title: Text(existing == null ? 'Add Product' : 'Edit Product'),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (previewUrl != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          previewUrl,
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 80,
                            alignment: Alignment.center,
                            color: Colors.grey.shade200,
                            child: const Text('Invalid image URL preview'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: imageUrlsCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Product Image URL(s)',
                              hintText: 'https://... (comma-separated for multiple)',
                            ),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 800,
                              imageQuality: 70,
                            );
                            if (picked == null) return;
                            final bytes = await picked.readAsBytes();
                            if (bytes.length > 450 * 1024) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Image too large (>450KB). Paste a hosted image URL instead.',
                                    ),
                                  ),
                                );
                              }
                              return;
                            }
                            final b64 = base64Encode(bytes);
                            final mime = picked.mimeType ?? 'image/jpeg';
                            final dataUri = 'data:$mime;base64,$b64';
                            imageUrlsCtrl.text = imageUrlsCtrl.text.trim().isEmpty
                                ? dataUri
                                : '${imageUrlsCtrl.text.trim()}, $dataUri';
                            setDialogState(() {});
                          },
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Product Name'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: skuCtrl,
                      decoration: const InputDecoration(labelText: 'SKU'),
                    ),
                    const SizedBox(height: 10),
                    if (data.categories.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: data.categories.any((c) => c.id == catId)
                            ? catId
                            : data.categories.first.id,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: data.categories
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            catId = v;
                            catName =
                                data.categories.firstWhere((c) => c.id == v).name;
                          }
                        },
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Price (₹)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: dealerCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Dealer (₹)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: mrpCtrl,
                            decoration: const InputDecoration(labelText: 'MRP (₹)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: stockCtrl,
                            decoration: const InputDecoration(labelText: 'Stock'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Featured Product'),
                      value: isFeatured,
                      onChanged: (v) => setDialogState(() => isFeatured = v),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        final name = nameCtrl.text.trim();
                        final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                        if (name.isEmpty || price <= 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please enter a valid Product Name and Price (> 0).',
                              ),
                            ),
                          );
                          return;
                        }

                        setDialogState(() => isSaving = true);
                        final now = DateTime.now();
                        final sku = skuCtrl.text.trim().isEmpty
                            ? 'AQP-${now.millisecondsSinceEpoch % 100000}'
                            : skuCtrl.text.trim();
                        final dealerPrice =
                            double.tryParse(dealerCtrl.text.trim());
                        final mrp = double.tryParse(mrpCtrl.text.trim());
                        final parsedUrls = imageUrlsCtrl.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();

                        final product = ProductModel(
                          id: existing?.id ?? '',
                          name: name,
                          sku: sku,
                          categoryId: catId,
                          categoryName: catName,
                          description: descCtrl.text.trim(),
                          price: price,
                          dealerPrice: (dealerPrice != null && dealerPrice > 0)
                              ? dealerPrice
                              : price * 0.82,
                          mrp: (mrp != null && mrp > 0) ? mrp : price * 1.15,
                          stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                          imageUrls: parsedUrls,
                          specifications: existing?.specifications ?? const {},
                          isFeatured: isFeatured,
                          isActive: true,
                          createdAt: existing?.createdAt ?? now,
                          updatedAt: now,
                        );

                        try {
                          await data.repo
                              .saveProduct(product)
                              .timeout(const Duration(seconds: 12));
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        } catch (e) {
                          if (ctx.mounted) {
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save product: $e'),
                              ),
                            );
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductsDataSource extends DataTableSource {
  final List<ProductModel> products;
  final void Function(ProductModel) onEdit;
  final void Function(ProductModel) onDelete;

  _ProductsDataSource(
    this.products, {
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= products.length) return null;
    final p = products[index];
    return DataRow(cells: [
      DataCell(Text(p.sku)),
      DataCell(Text(p.name)),
      DataCell(Text(p.categoryName)),
      DataCell(Text(AdminFormatters.currency(p.price))),
      DataCell(Text(AdminFormatters.currency(p.dealerPrice))),
      DataCell(
        Text(
          '${p.stock}',
          style: TextStyle(
            color: p.isLowStock ? Colors.red : null,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      DataCell(Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => onEdit(p),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => onDelete(p),
          ),
        ],
      )),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => products.length;

  @override
  int get selectedRowCount => 0;
}
