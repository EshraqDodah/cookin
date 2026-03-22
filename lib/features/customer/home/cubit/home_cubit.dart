// features/customer/home/cubit/home_cubit.dart
import 'package:cookin/features/customer/home/cubit/home_state.dart';
import 'package:cookin/features/customer/home/services/home_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final HomeService _service = HomeService();

  Future<void> loadHomeData() async {
    try {
      emit(HomeLoading());

      final categoriesMap = await _service.getCategoriesMap();
      final restaurants = await _service.getRestaurants();
      final products = await _service.getProducts();

      emit(
        HomeLoaded(
          restaurants: restaurants,
          products: products,
          categoriesMap: categoriesMap,
        ),
      );
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> refresh() async {
    await loadHomeData();
  }
}
