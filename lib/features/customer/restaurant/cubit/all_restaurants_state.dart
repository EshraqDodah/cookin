// features/customer/restaurant/cubit/all_restaurants_state.dart
part of 'all_restaurants_cubit.dart';

abstract class AllRestaurantsState {}

class AllRestaurantsInitial extends AllRestaurantsState {}

class AllRestaurantsLoading extends AllRestaurantsState {}

class AllRestaurantsLoaded extends AllRestaurantsState {
  final List<Restaurant> restaurants;

  AllRestaurantsLoaded(this.restaurants);
}

class AllRestaurantsError extends AllRestaurantsState {
  final String message;

  AllRestaurantsError(this.message);
}
