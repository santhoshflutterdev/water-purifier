class CartItemModel {
  final String productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final bool isDealerPrice;

  const CartItemModel({
    required this.productId,
    required this.productName,
    this.imageUrl = '',
    required this.unitPrice,
    required this.quantity,
    this.isDealerPrice = false,
  });

  double get lineTotal => unitPrice * quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: (map['productId'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      isDealerPrice: map['isDealerPrice'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'isDealerPrice': isDealerPrice,
      };

  CartItemModel copyWith({int? quantity, double? unitPrice}) {
    return CartItemModel(
      productId: productId,
      productName: productName,
      imageUrl: imageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      isDealerPrice: isDealerPrice,
    );
  }
}

