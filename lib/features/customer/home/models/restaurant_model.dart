class RestaurantModel {
  final String ownerId; // الـ uid بتاع صاحب المطعم
  final String ownerName; // اسم صاحب المطعم

  // بيانات المطعم
  final String name; // اسم المطعم
  final String? description; // وصف المطعم
  final String? imageUrl; // صورة المطعم
  final double? rating; // التقييم
  final int? reviewCount; // عدد التقييمات
  final String? cuisineType; // نوع الأكل
  final double? deliveryFee; // التوصيل
  final double? minOrder; // أقل طلب
  final bool isOpen; // مفتوح ولا لا
  final String? address; // العنوان
  final List<String>? categoryIds; // التصنيفات
  final int? productsCount; // عدد الأطباق

  RestaurantModel({
    required this.ownerId,
    required this.ownerName,
    required this.name,
    this.description,
    this.imageUrl,
    this.rating,
    this.reviewCount,
    this.cuisineType,
    this.deliveryFee,
    this.minOrder,
    this.isOpen = true,
    this.address,
    this.categoryIds,
    this.productsCount,
  });

  factory RestaurantModel.fromFirestore({
    required Map<String, dynamic> userData,
    Map<String, dynamic>? restaurantData,
    List<String>? categoryIds,
    int? productsCount,
  }) {
    return RestaurantModel(
      ownerId: userData['uid'] ?? '',
      ownerName: userData['name'] ?? '',

      name: restaurantData?['name'] ?? '',
      description: restaurantData?['description'],
      imageUrl: restaurantData?['imageUrl'],
      rating: (restaurantData?['rating'] ?? 0).toDouble(),
      reviewCount: restaurantData?['reviewCount'] ?? 0,
      cuisineType: restaurantData?['cuisineType'],
      deliveryFee: (restaurantData?['deliveryFee'] ?? 0).toDouble(),
      minOrder: (restaurantData?['minOrder'] ?? 0).toDouble(),
      isOpen: restaurantData?['isOpen'] ?? true,
      address: restaurantData?['address'],

      categoryIds: categoryIds,
      productsCount: productsCount,
    );
  }
}
