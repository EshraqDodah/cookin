import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/products/service/product_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductService productService;

  ProductCubit({ProductService? service})
    : productService = service ?? ProductService(),
      super(ProductInitial());

  List<Map<String, dynamic>> categories = [];

  Future<void> fetchCategories() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('categories')
          .get();
      categories = snapshot.docs.map((doc) {
        return {'id': doc.id, 'name': doc['name'] ?? ''};
      }).toList();
      emit(ProductCategoriesLoaded(categories));
    } catch (e) {
      emit(ProductError('Failed to load categories'));
    }
  }

  Future<void> addProduct({required Product product, XFile? image}) async {
    emit(ProductLoading());

    try {
      await productService.addProduct(product, image: image);
      emit(ProductSaved());
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> updateProduct({required Product product, XFile? image}) async {
    emit(ProductLoading());

    try {
      await productService.updateProduct(product, image: image);

      emit(ProductSaved());
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> deleteProduct(String productId) async {
    emit(ProductLoading());

    try {
      await productService.deleteProduct(productId);

      emit(ProductDeleted());
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
