class ProductModel {
  final String id;
  final String restaurantId; // تبع أي مطعم
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final String? categoryId;
  final bool isAvailable;
  final int? preparationTime; // وقت التحضير بالدقائق
  final DateTime? createdAt;

  ProductModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.categoryId,
    this.isAvailable = true,
    this.preparationTime,
    this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
      categoryId: json['categoryId'],
      isAvailable: json['isAvailable'] ?? true,
      preparationTime: json['preparationTime'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'isAvailable': isAvailable,
      'preparationTime': preparationTime,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
