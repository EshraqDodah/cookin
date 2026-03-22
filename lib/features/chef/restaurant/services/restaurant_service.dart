import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';

class RestaurantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createRestaurant(Restaurant restaurant) async {
    try {
      await _firestore.collection('restaurants').add(restaurant.toJson());
    } catch (e) {
      throw Exception('Failed to create restaurant: $e');
    }
  }

  Future<void> updateRestaurant(Restaurant restaurant) async {
    try {
      await _firestore
          .collection('restaurants')
          .doc(restaurant.id)
          .update(restaurant.toMap());
    } catch (e) {
      throw Exception('Failed to update restaurant: $e');
    }
  }

  Future<Restaurant?> getRestaurant(String restaurantId) async {
    try {
      final doc = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .get();
      if (doc.exists) {
        return Restaurant.fromJson(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get restaurant: $e');
    }
  }

  Future<List<Restaurant>> getRestaurantsByOwner(String ownerId) async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .where('ownerId', isEqualTo: ownerId)
          .get();

      return snapshot.docs
          .map((doc) => Restaurant.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get restaurants: $e');
    }
  }
}
