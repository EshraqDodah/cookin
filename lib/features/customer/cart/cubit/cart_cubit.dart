// features/customer/cart/cubit/cart_cubit.dart
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/customer/cart/models/cart_item_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final Map<String, CartItemModel> _cartItems = {};
  String? _currentRestaurantId;

  String? get currentRestaurantId => _currentRestaurantId;

  List<CartItemModel> get cartItems => _cartItems.values.toList();

  int get totalItems =>
      _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice {
    double total = 0;
    _cartItems.forEach((_, item) {
      total += item.price * item.quantity;
    });
    return total;
  }

  int getProductQuantity(String productId) {
    return _cartItems[productId]?.quantity ?? 0;
  }

  // Add to cart with restaurant validation
  void addToCart(Product product, String restaurantId) {
    // Check if trying to add from different restaurant
    if (_currentRestaurantId != null && _currentRestaurantId != restaurantId) {
      // Show dialog to confirm clearing cart
      emit(
        CartError(
          'You can only order from one restaurant at a time. Would you like to clear your cart and add from this restaurant?',
        ),
      );
      return;
    }

    _currentRestaurantId = restaurantId;

    if (_cartItems.containsKey(product.id)) {
      _cartItems[product.id] = _cartItems[product.id]!.copyWith(
        quantity: _cartItems[product.id]!.quantity + 1,
      );
    } else {
      _cartItems[product.id] = CartItemModel(
        productId: product.id,
        name: product.name,
        categoryId: product.categoryId,
        quantity: 1,
        price: product.price,
        imageUrl: product.imageUrl,
        description: product.description,
        restaurantId: restaurantId,
      );
    }
    emit(CartUpdated());
  }

  void removeFromCart(String productId) {
    if (_cartItems.containsKey(productId)) {
      final currentQuantity = _cartItems[productId]!.quantity;
      if (currentQuantity > 1) {
        _cartItems[productId] = _cartItems[productId]!.copyWith(
          quantity: currentQuantity - 1,
        );
      } else {
        _cartItems.remove(productId);
      }

      // Clear restaurant id if cart is empty
      if (_cartItems.isEmpty) {
        _currentRestaurantId = null;
      }

      emit(CartUpdated());
    }
  }

  void clearCart() {
    _cartItems.clear();
    _currentRestaurantId = null;
    emit(CartUpdated());
  }

  void clearError() {
    if (state is CartError) {
      emit(CartUpdated());
    }
  }

  // Force clear and add from new restaurant
  void forceClearAndAdd(Product product, String restaurantId) {
    _cartItems.clear();
    _currentRestaurantId = restaurantId;
    addToCart(product, restaurantId);
  }
}

//
// class CartItemModel {
//   final String productId;
//   final String name;
//   final String categoryId;
//   int quantity;
//   final double price;
//   final String imageUrl;
//   final String description;
//   final String restaurantId;
//
//   CartItemModel({
//     required this.productId,
//     required this.name,
//     required this.categoryId,
//     required this.quantity,
//     required this.price,
//     required this.imageUrl,
//     required this.description,
//     required this.restaurantId,
//   });
//
//   CartItemModel copyWith({
//     String? productId,
//     String? name,
//     String? categoryId,
//     int? quantity,
//     double? price,
//     String? imageUrl,
//     String? description,
//     String? restaurantId,
//   }) {
//     return CartItemModel(
//       productId: productId ?? this.productId,
//       name: name ?? this.name,
//       categoryId: categoryId ?? this.categoryId,
//       quantity: quantity ?? this.quantity,
//       price: price ?? this.price,
//       imageUrl: imageUrl ?? this.imageUrl,
//       description: description ?? this.description,
//       restaurantId: restaurantId ?? this.restaurantId,
//     );
//   }
//
//   double get total => quantity * price;
// }
// features/customer/cart/cubit/cart_cubit.dart
// import 'dart:convert';
//
// import 'package:cookin/features/chef/products/models/product_model.dart';
// import 'package:cookin/features/customer/cart/models/cart_item_model.dart'; // ✅ استورد من هنا
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// part 'cart_state.dart';
//
// class CartCubit extends Cubit<CartState> {
//   CartCubit() : super(CartInitial()) {
//     _loadCart();
//   }
//
//   final Map<String, CartItemModel> _cartItems = {};
//   String? _currentRestaurantId;
//   late SharedPreferences _prefs;
//
//   String? get currentRestaurantId => _currentRestaurantId;
//
//   List<CartItemModel> get cartItems => _cartItems.values.toList();
//
//   int get totalItems =>
//       _cartItems.values.fold(0, (sum, item) => sum + item.quantity);
//
//   double get totalPrice {
//     return _cartItems.values.fold(
//       0,
//       (sum, item) => sum + (item.price * item.quantity),
//     );
//   }
//
//   int getProductQuantity(String productId) {
//     return _cartItems[productId]?.quantity ?? 0;
//   }
//
//   Future<void> _initPrefs() async {
//     _prefs = await SharedPreferences.getInstance();
//   }
//
//   Future<void> _saveCart() async {
//     final cartData = _cartItems.map(
//       (key, item) => MapEntry(key, item.toJson()),
//     );
//     await _prefs.setString('cart', jsonEncode(cartData));
//     await _prefs.setString('current_restaurant_id', _currentRestaurantId ?? '');
//   }
//
//   Future<void> _loadCart() async {
//     await _initPrefs();
//     final cartString = _prefs.getString('cart');
//     if (cartString != null) {
//       final Map<String, dynamic> cartData = jsonDecode(cartString);
//       cartData.forEach((key, value) {
//         _cartItems[key] = CartItemModel.fromJson(value);
//       });
//     }
//     _currentRestaurantId = _prefs.getString('current_restaurant_id');
//     emit(CartUpdated());
//   }
//
//   void addToCart(Product product, String restaurantId) {
//     emit(CartLoading());
//
//     if (_currentRestaurantId != null && _currentRestaurantId != restaurantId) {
//       emit(CartError('You can only order from one restaurant at a time.'));
//       return;
//     }
//
//     _currentRestaurantId = restaurantId;
//
//     if (_cartItems.containsKey(product.id)) {
//       _cartItems[product.id] = _cartItems[product.id]!.copyWith(
//         quantity: _cartItems[product.id]!.quantity + 1,
//       );
//     } else {
//       _cartItems[product.id] = CartItemModel(
//         productId: product.id,
//         name: product.name,
//         categoryId: product.categoryId,
//         quantity: 1,
//         price: product.price,
//         imageUrl: product.imageUrl,
//         description: product.description,
//         restaurantId: restaurantId,
//       );
//     }
//
//     _saveCart();
//     emit(CartUpdated());
//   }
//
//   void removeFromCart(String productId) {
//     emit(CartLoading());
//
//     if (_cartItems.containsKey(productId)) {
//       final currentQuantity = _cartItems[productId]!.quantity;
//       if (currentQuantity > 1) {
//         _cartItems[productId] = _cartItems[productId]!.copyWith(
//           quantity: currentQuantity - 1,
//         );
//       } else {
//         _cartItems.remove(productId);
//       }
//
//       if (_cartItems.isEmpty) {
//         _currentRestaurantId = null;
//       }
//
//       _saveCart();
//       emit(CartUpdated());
//     }
//   }
//
//   void clearCart() {
//     emit(CartLoading());
//     _cartItems.clear();
//     _currentRestaurantId = null;
//     _saveCart();
//     emit(CartUpdated());
//   }
//
//   void clearError() {
//     if (state is CartError) {
//       emit(CartUpdated());
//     }
//   }
//
//   void forceClearAndAdd(Product product, String restaurantId) {
//     _cartItems.clear();
//     _currentRestaurantId = restaurantId;
//     addToCart(product, restaurantId);
//   }
// }
