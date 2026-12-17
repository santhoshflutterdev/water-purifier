import 'date_parser.dart';

class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String categoryId;
  final String categoryName;
  final String brand;
  final String description;
  final double price;
  final double dealerPrice;
  final double mrp;
  final int stock;
  final int lowStockThreshold;
  final List<String> imageUrls;
  final Map<String, String> specifications;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.categoryId,
    required this.categoryName,
    this.brand = 'AquaPure',
    required this.description,
    required this.price,
    required this.dealerPrice,
    required this.mrp,
    required this.stock,
    this.lowStockThreshold = 10,
    this.imageUrls = const [],
    this.specifications = const {},
    this.rating = 4.5,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isInStock => stock > 0;
  bool get isLowStock => stock > 0 && stock <= lowStockThreshold;
  double get discountPercent =>
      mrp > price ? ((mrp - price) / mrp) * 100 : 0;

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawImages = map['imageUrls'] as List<dynamic>? ?? const [];
    final rawSpecs = map['specifications'] as Map<String, dynamic>? ?? const {};
    return ProductModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      categoryId: (map['categoryId'] ?? '').toString(),
      categoryName: (map['categoryName'] ?? '').toString(),
      brand: (map['brand'] ?? 'AquaPure').toString(),
      description: (map['description'] ?? '').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      dealerPrice: (map['dealerPrice'] as num?)?.toDouble() ??
          ((map['price'] as num?)?.toDouble() ?? 0.0) * 0.82,
      mrp: (map['mrp'] as num?)?.toDouble() ??
          ((map['price'] as num?)?.toDouble() ?? 0.0) * 1.15,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (map['lowStockThreshold'] as num?)?.toInt() ?? 10,
      imageUrls: rawImages.map((e) => e.toString()).toList(),
      specifications: rawSpecs.map((k, v) => MapEntry(k, v.toString())),
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      isFeatured: map['isFeatured'] == true,
      isActive: map['isActive'] != false,
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'sku': sku,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'brand': brand,
        'description': description,
        'price': price,
        'dealerPrice': dealerPrice,
        'mrp': mrp,
        'stock': stock,
        'lowStockThreshold': lowStockThreshold,
        'imageUrls': imageUrls,
        'specifications': specifications,
        'rating': rating,
        'reviewCount': reviewCount,
        'isFeatured': isFeatured,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  ProductModel copyWith({
    String? name,
    String? sku,
    String? categoryId,
    String? categoryName,
    String? brand,
    String? description,
    double? price,
    double? dealerPrice,
    double? mrp,
    int? stock,
    int? lowStockThreshold,
    List<String>? imageUrls,
    Map<String, String>? specifications,
    double? rating,
    int? reviewCount,
    bool? isFeatured,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      dealerPrice: dealerPrice ?? this.dealerPrice,
      mrp: mrp ?? this.mrp,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      imageUrls: imageUrls ?? this.imageUrls,
      specifications: specifications ?? this.specifications,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

