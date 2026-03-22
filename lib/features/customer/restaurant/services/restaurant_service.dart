import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';

class RestaurantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Product>> getRestaurantProducts(String restaurantId) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('restaurantId', isEqualTo: restaurantId)
          .get();

      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Map<String, String>> getCategoriesMap() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return {for (var doc in snapshot.docs) doc.id: doc['name'] as String};
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }
}
