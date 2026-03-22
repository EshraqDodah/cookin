import 'package:cookin/features/chef/restaurant/cubit/restaurant_state.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/chef/restaurant/services/restaurant_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RestaurantCubit extends Cubit<RestaurantState> {
  final RestaurantService restaurantService = RestaurantService();

  RestaurantCubit() : super(RestaurantInitial());

  Future<void> createRestaurant(Restaurant restaurant) async {
    emit(RestaurantLoading());

    try {
      await restaurantService.createRestaurant(restaurant);

      emit(RestaurantSuccess("Restaurant created"));
    } catch (e) {
      emit(RestaurantError(e.toString()));
    }
  }

  Future<void> updateRestaurant(Restaurant restaurant) async {
    emit(RestaurantLoading());
    try {
      await restaurantService.updateRestaurant(restaurant);
      emit(RestaurantSuccess("Restaurant Updated"));
    } catch (e) {
      emit(RestaurantError(e.toString()));
    }
  }
}
