import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  String id;
  String name;
  double price;
  String description;
  String categoryId;
  Map<String, bool> availableFor;
  int prepTime;
  bool isAvailable;
  String imageUrl;
  Timestamp createdAt;
  String ownerId;
  String restaurantId;
  final String? restaurantName;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.categoryId,
    required this.availableFor,
    required this.prepTime,
    required this.isAvailable,
    required this.imageUrl,
    required this.createdAt,
    required this.ownerId,
    required this.restaurantId,
    this.restaurantName,
  });

  factory Product.fromMap(Map<String, dynamic> map, String id) {
    return Product(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      categoryId: map['categoryId'] ?? '',
      availableFor: Map<String, bool>.from(map['availableFor'] ?? {}),
      prepTime: map['prepTime'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      imageUrl: map['imageUrl'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      ownerId: map['ownerId'] ?? '',
      restaurantId: map['restaurantId'] ?? '',
      restaurantName: map['restaurantName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'categoryId': categoryId,
      'availableFor': availableFor,
      'prepTime': prepTime,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'ownerId': ownerId,
      'restaurantId': restaurantId,
    };
  }
}
