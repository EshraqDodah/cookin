import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/customer/review/models/review_model.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addReview(ReviewModel review) async {
    try {
      await _firestore.collection('reviews').doc(review.id).set(review.toMap());

      await _updateRestaurantRating(review.restaurantId);
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }

  Future<void> _updateRestaurantRating(String restaurantId) async {
    try {
      final reviewsSnapshot = await _firestore
          .collection('reviews')
          .where('restaurantId', isEqualTo: restaurantId)
          .get();

      if (reviewsSnapshot.docs.isEmpty) return;

      double totalRating = 0;
      for (var doc in reviewsSnapshot.docs) {
        totalRating += (doc.data()['rating'] ?? 0).toDouble();
      }
      final averageRating = totalRating / reviewsSnapshot.docs.length;

      await _firestore.collection('restaurants').doc(restaurantId).update({
        'rating': averageRating,
      });
    } catch (e) {
      print('Error updating restaurant rating: $e');
    }
  }

  Future<List<ReviewModel>> getRestaurantReviews(String restaurantId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('restaurantId', isEqualTo: restaurantId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get reviews: $e');
    }
  }

  Future<bool> isOrderRated(String orderId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('orderId', isEqualTo: orderId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
