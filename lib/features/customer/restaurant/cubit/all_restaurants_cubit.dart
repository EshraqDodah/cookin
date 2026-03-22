// features/customer/restaurants/cubit/all_restaurants_cubit.dart
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/customer/restaurant/services/all_restaurants_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'all_restaurants_state.dart';

class AllRestaurantsCubit extends Cubit<AllRestaurantsState> {
  AllRestaurantsCubit() : super(AllRestaurantsInitial());

  final AllRestaurantsService _service = AllRestaurantsService();

  Future<void> loadAllRestaurants() async {
    emit(AllRestaurantsLoading());
    try {
      final restaurants = await _service.getAllRestaurants();
      emit(AllRestaurantsLoaded(restaurants));
    } catch (e) {
      emit(AllRestaurantsError(e.toString()));
    }
  }
}
