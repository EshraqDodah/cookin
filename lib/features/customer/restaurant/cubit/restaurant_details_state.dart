// restaurant_details_state.dart
part of 'restaurant_details_cubit.dart';

abstract class RestaurantDetailsState {}

class RestaurantDetailsInitial extends RestaurantDetailsState {}

class RestaurantDetailsLoading extends RestaurantDetailsState {}

class RestaurantDetailsLoaded extends RestaurantDetailsState {}

class RestaurantDetailsError extends RestaurantDetailsState {
  final String message;

  RestaurantDetailsError(this.message);
}

class RestaurantDetailsCartUpdated extends RestaurantDetailsState {}
