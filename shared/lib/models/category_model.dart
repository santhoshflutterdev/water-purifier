import 'date_parser.dart';

class CategoryModel {
  final String id;
  final String name;
  final String description;
  final String iconName;
  final String imageUrl;
  final int sortOrder;
  final bool isActive;
  final int productCount;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.iconName = 'water_drop',
    this.imageUrl = '',
    this.sortOrder = 0,
    this.isActive = true,
    this.productCount = 0,
    required this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return CategoryModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      iconName: (map['iconName'] ?? 'water_drop').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] != false,
      productCount: (map['productCount'] as num?)?.toInt() ?? 0,
      createdAt: parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'iconName': iconName,
        'imageUrl': imageUrl,
        'sortOrder': sortOrder,
        'isActive': isActive,
        'productCount': productCount,
        'createdAt': createdAt.toIso8601String(),
      };
}

