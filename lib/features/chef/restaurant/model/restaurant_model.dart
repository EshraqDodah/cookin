import 'package:cloud_firestore/cloud_firestore.dart';

class Restaurant {
  String? id;
  final String ownerId;
  final String name;
  final String description;
  final String location;
  final String phone;
  final String openingTime;
  final String closingTime;
  final String deliveryFee;
  final String deliveryTime;
  final String? imageUrl;

  // Optional / Future Fields
  final double? rating;
  final int? ordersCount;
  final int? viewsCount;
  final List<String>? categories;
  final bool? isOpen;
  final double? discount;
  final double? deliveryFeeExtra;
  final double? latitude;
  final double? longitude;
  final List<String>? images;

  Restaurant({
    this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.location,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
    this.deliveryFee = '', // default empty
    this.deliveryTime = '', // default empty
    this.imageUrl,
    this.rating,
    this.ordersCount,
    this.viewsCount,
    this.categories,
    this.isOpen,
    this.discount,
    this.deliveryFeeExtra,
    this.latitude,
    this.longitude,
    this.images,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'phone': phone,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'deliveryFee': deliveryFee,
      'deliveryTime': deliveryTime,
      'imageUrl': imageUrl,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
      'rating': rating ?? 0.0,
      'ordersCount': ordersCount ?? 0,
      'viewsCount': viewsCount ?? 0,
      'categories': categories ?? [],
      'isOpen': isOpen ?? true,
      'discount': discount ?? 0.0,
      'deliveryFeeExtra': deliveryFeeExtra ?? 0.0,
      'latitude': latitude ?? 0.0,
      'longitude': longitude ?? 0.0,
      'images': images ?? [],
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'phone': phone,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'deliveryFee': deliveryFee,
      'deliveryTime': deliveryTime,
      'imageUrl': imageUrl,
      'ownerId': ownerId,
      if (rating != null) 'rating': rating,
      if (ordersCount != null) 'ordersCount': ordersCount,
      if (viewsCount != null) 'viewsCount': viewsCount,
      if (categories != null) 'categories': categories,
      if (isOpen != null) 'isOpen': isOpen,
      if (discount != null) 'discount': discount,
      if (deliveryFeeExtra != null) 'deliveryFeeExtra': deliveryFeeExtra,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (images != null) 'images': images,
      // لا نضيف createdAt في التحديث
    };
  }

  factory Restaurant.fromJson(Map<String, dynamic> json, String id) {
    return Restaurant(
      id: id,
      ownerId: json['ownerId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      phone: json['phone'] ?? '',
      openingTime: json['openingTime'] ?? '',
      closingTime: json['closingTime'] ?? '',
      deliveryFee: json['deliveryFee'] ?? '',
      deliveryTime: json['deliveryTime'] ?? '',
      imageUrl: json['imageUrl'],
      rating: json['rating']?.toDouble(),
      ordersCount: json['ordersCount'],
      viewsCount: json['viewsCount'],
      categories: json['categories'] != null
          ? List<String>.from(json['categories'])
          : null,
      isOpen: json['isOpen'],
      discount: json['discount']?.toDouble(),
      deliveryFeeExtra: json['deliveryFeeExtra']?.toDouble(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      images: json['images'] != null ? List<String>.from(json['images']) : null,
    );
  }
}
