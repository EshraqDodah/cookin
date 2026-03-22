// features/customer/order/cubit/order_cubit.dart
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitial());

  final OrderService _orderService = OrderService();

  Future<void> createOrder(OrderModel order) async {
    emit(OrderLoading());
    try {
      await _orderService.createOrder(order);
      emit(OrderCreated());
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> loadCustomerOrders() async {
    emit(OrderLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('uid') ?? '';
      final orders = await _orderService.getCustomerOrders(userId);
      emit(OrderLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      await _orderService.updateOrderStatus(orderId, 'cancelled');
      await loadCustomerOrders();
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
