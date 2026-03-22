// features/customer/restaurants/services/all_restaurants_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';

class AllRestaurantsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Restaurant>> getAllRestaurants() async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .orderBy('name')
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
      throw Exception('Failed to load all restaurants: $e');
    }
  }
}
