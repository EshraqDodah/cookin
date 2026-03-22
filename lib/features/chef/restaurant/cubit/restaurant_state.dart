abstract class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantSuccess extends RestaurantState {
  final dynamic data;

  RestaurantSuccess(this.data);
}

class RestaurantError extends RestaurantState {
  final String message;

  RestaurantError(this.message);
}
