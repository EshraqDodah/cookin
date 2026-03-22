// features/customer/cart/models/cart_item_model.dart
class CartItemModel {
  final String productId;
  final String name;
  final String categoryId;
  int quantity;
  final double price;
  final String imageUrl;
  final String description;
  final String restaurantId; // ✅ أضفنا restaurantId

  CartItemModel({
    required this.productId,
    required this.name,
    required this.categoryId,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.restaurantId, // ✅ مطلوب الآن
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'categoryId': categoryId,
    'quantity': quantity,
    'price': price,
    'imageUrl': imageUrl,
    'description': description,
    'restaurantId': restaurantId,
  };

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'],
      name: json['name'],
      categoryId: json['categoryId'],
      quantity: json['quantity'],
      price: json['price'].toDouble(),
      imageUrl: json['imageUrl'],
      description: json['description'],
      restaurantId: json['restaurantId'] ?? '',
    );
  }

  CartItemModel copyWith({
    String? productId,
    String? name,
    String? categoryId,
    int? quantity,
    double? price,
    String? imageUrl,
    String? description,
    String? restaurantId,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      restaurantId: restaurantId ?? this.restaurantId,
    );
  }

  double get total => quantity * price;
}
