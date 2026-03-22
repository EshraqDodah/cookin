import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/restaurant/services/cloudinary_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class ProductService {
  final FirebaseFirestore firestore;
  final CloudinaryService cloudinary;

  ProductService({FirebaseFirestore? firestore, CloudinaryService? cloudinary})
    : firestore = firestore ?? FirebaseFirestore.instance,
      cloudinary = cloudinary ?? CloudinaryService();

  Future<void> addProduct(Product product, {XFile? image}) async {
    final currentUser = FirebaseAuth.instance.currentUser!;

    final restaurantSnapshot = await firestore
        .collection('restaurants')
        .where('ownerId', isEqualTo: currentUser.uid)
        .limit(1)
        .get();

    if (restaurantSnapshot.docs.isEmpty) {
      throw Exception('No restaurant found for current user');
    }

    final restaurantId = restaurantSnapshot.docs.first.id;

    String? imageUrl;
    if (image != null) {
      imageUrl = await cloudinary.uploadImage(image); // هنا نحول XFile لـ File
    }

    final newProduct = Product(
      id: '',
      name: product.name,
      price: product.price,
      description: product.description,
      categoryId: product.categoryId,
      availableFor: product.availableFor,
      prepTime: product.prepTime,
      isAvailable: product.isAvailable,
      imageUrl: imageUrl ?? '',
      createdAt: product.createdAt,
      ownerId: currentUser.uid,
      restaurantId: restaurantId,
    );

    final docRef = await firestore
        .collection('products')
        .add(newProduct.toMap());
    newProduct.id = docRef.id;
  }

  Future<void> updateProduct(Product product, {XFile? image}) async {
    String imageUrl = product.imageUrl;

    // إذا المستخدم رفع صورة جديدة
    if (image != null) {
      imageUrl = await cloudinary.uploadImage(image);
    }

    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      price: product.price,
      description: product.description,
      categoryId: product.categoryId,
      availableFor: product.availableFor,
      prepTime: product.prepTime,
      isAvailable: product.isAvailable,
      imageUrl: imageUrl,
      createdAt: product.createdAt,
      ownerId: product.ownerId,
      restaurantId: product.restaurantId,
    );

    await firestore
        .collection('products')
        .doc(product.id)
        .update(updatedProduct.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await firestore.collection('products').doc(productId).delete();
  }
}
