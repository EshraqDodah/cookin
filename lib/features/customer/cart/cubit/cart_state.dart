// features/customer/cart/cubit/cart_state.dart
part of 'cart_cubit.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartUpdated extends CartState {}

class CartError extends CartState {
  final String message;

  CartError(this.message);
}

// features/customer/cart/cubit/cart_state.dart
// part of 'cart_cubit.dart';
//
// abstract class CartState {}
//
// class CartInitial extends CartState {}
//
// class CartLoading extends CartState {}
//
// class CartUpdated extends CartState {}
//
// class CartError extends CartState {
//   final String message;
//
//   CartError(this.message);
// }
