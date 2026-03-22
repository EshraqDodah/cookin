abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductSaved extends ProductState {}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);
}

class ProductDeleted extends ProductState {}

class ProductCategoriesLoaded extends ProductState {
  final List<Map<String, dynamic>> categories;

  ProductCategoriesLoaded(this.categories);
}
