import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Restaurant> restaurants;
  final List<Product> products;
  final Map<String, String> categoriesMap;

  HomeLoaded({
    required this.restaurants,
    required this.products,
    required this.categoriesMap,
  });
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}
