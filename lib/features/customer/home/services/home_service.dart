import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';

class HomeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, String>> getCategoriesMap() async {
    try {
      final snapshot = await _firestore.collection('categories').get();

      return {for (var doc in snapshot.docs) doc.id: doc['name'] as String};
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<List<Restaurant>> getRestaurants() async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .limit(5)
          .get();

      return snapshot.docs.map((doc) {
        return Restaurant(
          id: doc.id,
          ownerId: doc['ownerId'] ?? '',
          name: doc['name'] ?? '',
          description: doc['description'] ?? '',
          location: doc['location'] ?? '',
          phone: doc['phone'] ?? '',
          openingTime: doc['openingTime'] ?? '',
          closingTime: doc['closingTime'] ?? '',
          deliveryFee: doc['deliveryFee'] ?? '',
          deliveryTime: doc['deliveryTime'] ?? '',
          imageUrl: doc['imageUrl'],
          rating: doc['rating']?.toDouble(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to load restaurants: $e');
    }
  }

  Future<List<Product>> getProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();

      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }
}
