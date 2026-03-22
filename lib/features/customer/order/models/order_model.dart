// features/customer/order/models/order_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final String restaurantId;
  final String? restaurantName;
  final String customerName;
  final String customerPhone;
  final String address;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double total;
  final String paymentMethod;
  final String orderStatus;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final bool isRated; // ✅ إضافة حقل التقييم

  OrderModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    this.restaurantName,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.total,
    required this.paymentMethod,
    required this.orderStatus,
    required this.createdAt,
    this.deliveredAt,
    this.isRated = false, // ✅ القيمة الافتراضية false
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'restaurantId': restaurantId,
      if (restaurantName != null) 'restaurantName': restaurantName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'address': address,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'serviceFee': serviceFee,
      'total': total,
      'paymentMethod': paymentMethod,
      'orderStatus': orderStatus,
      'createdAt': Timestamp.fromDate(createdAt),
      if (deliveredAt != null) 'deliveredAt': Timestamp.fromDate(deliveredAt!),
      'isRated': isRated, // ✅ إضافة الحقل
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      restaurantId: map['restaurantId'] ?? '',
      restaurantName: map['restaurantName'],
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      address: map['address'] ?? '',
      items: (map['items'] as List)
          .map((item) => OrderItemModel.fromMap(item))
          .toList(),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 0).toDouble(),
      serviceFee: (map['serviceFee'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? '',
      orderStatus: map['orderStatus'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      deliveredAt: map['deliveredAt'] != null
          ? (map['deliveredAt'] as Timestamp).toDate()
          : null,
      isRated: map['isRated'] ?? false, // ✅ قراءة الحقل
    );
  }
}

class OrderItemModel {
  final String productId;
  final String name;
  final String categoryId;
  final int quantity;
  final double price;
  final String imageUrl;
  final String description;

  OrderItemModel({
    required this.productId,
    required this.name,
    required this.categoryId,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'categoryId': categoryId,
      'quantity': quantity,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      categoryId: map['categoryId'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
    );
  }

  double get total => quantity * price;
}
