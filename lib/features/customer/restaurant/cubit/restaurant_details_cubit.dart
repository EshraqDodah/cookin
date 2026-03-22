// // restaurant_details_cubit.dart
// import 'dart:convert';
//
// import 'package:cookin/features/chef/products/models/product_model.dart';
// import 'package:cookin/features/customer/restaurant/services/restaurant_service.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// part 'restaurant_details_state.dart';
//
// class RestaurantDetailsCubit extends Cubit<RestaurantDetailsState> {
//   final RestaurantService _restaurantService;
//   late SharedPreferences _prefs;
//   String? _currentRestaurantId;
//   double _deliveryFee = 0;
//
//   RestaurantDetailsCubit({RestaurantService? restaurantService})
//     : _restaurantService = restaurantService ?? RestaurantService(),
//       super(RestaurantDetailsInitial()) {
//     _initPrefs();
//   }
//
//   Future<void> _initPrefs() async {
//     _prefs = await SharedPreferences.getInstance();
//     _loadCartFromPrefs();
//   }
//
//   List<Product> _products = [];
//   Map<String, String> _categoriesMap = {};
//
//   // Cart management
//   final Map<String, CartItemModel> _cartItems = {};
//
//   List<Product> get products => _products;
//
//   Map<String, String> get categoriesMap => _categoriesMap;
//
//   double get deliveryFee => _deliveryFee;
//
//   // Cart getters
//   int get totalItems =>
//       _cartItems.values.fold(0, (sum, item) => sum + item.quantity);
//
//   double get subtotal {
//     double total = 0;
//     _cartItems.forEach((_, item) {
//       total += item.price * item.quantity;
//     });
//     return total;
//   }
//
//   double get totalPrice => subtotal + _deliveryFee;
//
//   List<CartItemModel> get cartItems => _cartItems.values.toList();
//
//   String? get currentRestaurantId => _currentRestaurantId;
//
//   // Get quantity for a specific product
//   int getProductQuantity(String productId) {
//     return _cartItems[productId]?.quantity ?? 0;
//   }
//
//   // Save cart to SharedPreferences
//   Future<void> _saveCartToPrefs() async {
//     final cartData = _cartItems.map(
//       (key, item) => MapEntry(key, item.toJson()),
//     );
//     await _prefs.setString('cart', jsonEncode(cartData));
//     await _prefs.setString('current_restaurant_id', _currentRestaurantId ?? '');
//     await _prefs.setDouble('delivery_fee', _deliveryFee);
//   }
//
//   // Load cart from SharedPreferences
//   Future<void> _loadCartFromPrefs() async {
//     final cartString = _prefs.getString('cart');
//     if (cartString != null) {
//       final Map<String, dynamic> cartData = jsonDecode(cartString);
//       cartData.forEach((key, value) {
//         _cartItems[key] = CartItemModel.fromJson(value);
//       });
//     }
//
//     _currentRestaurantId = _prefs.getString('current_restaurant_id');
//     _deliveryFee = _prefs.getDouble('delivery_fee') ?? 0;
//
//     emit(RestaurantDetailsCartUpdated());
//   }
//
//   Future<void> loadProducts(
//     String restaurantId, {
//     double deliveryFee = 0,
//   }) async {
//     try {
//       emit(RestaurantDetailsLoading());
//
//       _currentRestaurantId = restaurantId;
//       _deliveryFee = deliveryFee;
//
//       // Save to prefs
//       await _saveCartToPrefs();
//
//       final results = await Future.wait([
//         _restaurantService.getRestaurantProducts(restaurantId),
//         _restaurantService.getCategoriesMap(),
//       ]);
//
//       _products = results[0] as List<Product>;
//       _categoriesMap = results[1] as Map<String, String>;
//
//       emit(RestaurantDetailsLoaded());
//     } catch (e) {
//       emit(RestaurantDetailsError(e.toString()));
//     }
//   }
//
//   List<String> get categories {
//     final uniqueIds = _products.map((p) => p.categoryId).toSet().toList();
//     return uniqueIds.map((id) => _categoriesMap[id] ?? id).toList();
//   }
//
//   void addToCart(String productId) {
//     final product = _products.firstWhere((p) => p.id == productId);
//
//     if (_cartItems.containsKey(productId)) {
//       _cartItems[productId] = _cartItems[productId]!.copyWith(
//         quantity: _cartItems[productId]!.quantity + 1,
//       );
//     } else {
//       _cartItems[productId] = CartItemModel(
//         productId: product.id,
//         name: product.name,
//         categoryId: product.categoryId,
//         quantity: 1,
//         price: product.price,
//         imageUrl: product.imageUrl,
//         description: product.description,
//       );
//     }
//
//     _saveCartToPrefs();
//     emit(RestaurantDetailsCartUpdated());
//   }
//
//   void removeFromCart(String productId) {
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
//       _saveCartToPrefs();
//       emit(RestaurantDetailsCartUpdated());
//     }
//   }
//
//   List<Product> getProductsByCategory(int categoryIndex) {
//     if (categoryIndex >= _products.length) return [];
//
//     final uniqueIds = _products.map((p) => p.categoryId).toSet().toList();
//     final selectedId = uniqueIds[categoryIndex];
//
//     return _products.where((p) => p.categoryId == selectedId).toList();
//   }
//
//   void clearCart() {
//     _cartItems.clear();
//     _currentRestaurantId = null;
//     _deliveryFee = 0;
//     _saveCartToPrefs();
//     emit(RestaurantDetailsCartUpdated());
//   }
//
//   // Get category name for a product
//   String getCategoryName(String categoryId) {
//     return _categoriesMap[categoryId] ?? categoryId;
//   }
// }
//
// // Cart Item Model
// class CartItemModel {
//   final String productId;
//   final String name;
//   final String categoryId;
//   int quantity;
//   final double price;
//   final String imageUrl;
//   final String description;
//
//   CartItemModel({
//     required this.productId,
//     required this.name,
//     required this.categoryId,
//     required this.quantity,
//     required this.price,
//     required this.imageUrl,
//     required this.description,
//   });
//
//   Map<String, dynamic> toJson() => {
//     'productId': productId,
//     'name': name,
//     'categoryId': categoryId,
//     'quantity': quantity,
//     'price': price,
//     'imageUrl': imageUrl,
//     'description': description,
//   };
//
//   factory CartItemModel.fromJson(Map<String, dynamic> json) {
//     return CartItemModel(
//       productId: json['productId'],
//       name: json['name'],
//       categoryId: json['categoryId'],
//       quantity: json['quantity'],
//       price: json['price'],
//       imageUrl: json['imageUrl'],
//       description: json['description'],
//     );
//   }
//
//   CartItemModel copyWith({
//     String? productId,
//     String? name,
//     String? categoryId,
//     int? quantity,
//     double? price,
//     String? imageUrl,
//     String? description,
//   }) {
//     return CartItemModel(
//       productId: productId ?? this.productId,
//       name: name ?? this.name,
//       categoryId: categoryId ?? this.categoryId,
//       quantity: quantity ?? this.quantity,
//       price: price ?? this.price,
//       imageUrl: imageUrl ?? this.imageUrl,
//       description: description ?? this.description,
//     );
//   }
//
//   double get total => quantity * price;
// }

// features/customer/restaurant/cubit/restaurant_details_cubit.dart
import 'dart:convert';

import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/customer/cart/models/cart_item_model.dart'; // ✅ استورد من هنا
import 'package:cookin/features/customer/restaurant/services/restaurant_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'restaurant_details_state.dart';

class RestaurantDetailsCubit extends Cubit<RestaurantDetailsState> {
  final RestaurantService _restaurantService;
  late SharedPreferences _prefs;
  String? _currentRestaurantId;
  double _deliveryFee = 0;

  RestaurantDetailsCubit({RestaurantService? restaurantService})
    : _restaurantService = restaurantService ?? RestaurantService(),
      super(RestaurantDetailsInitial()) {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadCartFromPrefs();
  }

  List<Product> _products = [];
  Map<String, String> _categoriesMap = {};

  // Cart management
  final Map<String, CartItemModel> _cartItems = {};

  List<Product> get products => _products;

  Map<String, String> get categoriesMap => _categoriesMap;

  double get deliveryFee => _deliveryFee;

  int get totalItems =>
      _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    double total = 0;
    _cartItems.forEach((_, item) {
      total += item.price * item.quantity;
    });
    return total;
  }

  double get totalPrice => subtotal + _deliveryFee;

  List<CartItemModel> get cartItems => _cartItems.values.toList();

  String? get currentRestaurantId => _currentRestaurantId;

  int getProductQuantity(String productId) {
    return _cartItems[productId]?.quantity ?? 0;
  }

  Future<void> _saveCartToPrefs() async {
    final cartData = _cartItems.map(
      (key, item) => MapEntry(key, item.toJson()),
    );
    await _prefs.setString('cart', jsonEncode(cartData));
    await _prefs.setString('current_restaurant_id', _currentRestaurantId ?? '');
    await _prefs.setDouble('delivery_fee', _deliveryFee);
  }

  Future<void> _loadCartFromPrefs() async {
    final cartString = _prefs.getString('cart');
    if (cartString != null) {
      final Map<String, dynamic> cartData = jsonDecode(cartString);
      cartData.forEach((key, value) {
        _cartItems[key] = CartItemModel.fromJson(value);
      });
    }

    _currentRestaurantId = _prefs.getString('current_restaurant_id');
    _deliveryFee = _prefs.getDouble('delivery_fee') ?? 0;

    emit(RestaurantDetailsCartUpdated());
  }

  Future<void> loadProducts(
    String restaurantId, {
    double deliveryFee = 0,
  }) async {
    try {
      emit(RestaurantDetailsLoading());

      _currentRestaurantId = restaurantId;
      _deliveryFee = deliveryFee;

      await _saveCartToPrefs();

      final results = await Future.wait([
        _restaurantService.getRestaurantProducts(restaurantId),
        _restaurantService.getCategoriesMap(),
      ]);

      _products = results[0] as List<Product>;
      _categoriesMap = results[1] as Map<String, String>;

      emit(RestaurantDetailsLoaded());
    } catch (e) {
      emit(RestaurantDetailsError(e.toString()));
    }
  }

  List<String> get categories {
    final uniqueIds = _products.map((p) => p.categoryId).toSet().toList();
    return uniqueIds.map((id) => _categoriesMap[id] ?? id).toList();
  }

  void addToCart(String productId) {
    final product = _products.firstWhere((p) => p.id == productId);

    if (_cartItems.containsKey(productId)) {
      _cartItems[productId] = _cartItems[productId]!.copyWith(
        quantity: _cartItems[productId]!.quantity + 1,
      );
    } else {
      _cartItems[productId] = CartItemModel(
        productId: product.id,
        name: product.name,
        categoryId: product.categoryId,
        quantity: 1,
        price: product.price,
        imageUrl: product.imageUrl,
        description: product.description,
        restaurantId: _currentRestaurantId ?? '', // ✅ هذا موجود
      );
    }

    _saveCartToPrefs();
    emit(RestaurantDetailsCartUpdated());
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

      _saveCartToPrefs();
      emit(RestaurantDetailsCartUpdated());
    }
  }

  List<Product> getProductsByCategory(int categoryIndex) {
    if (categoryIndex >= _products.length) return [];

    final uniqueIds = _products.map((p) => p.categoryId).toSet().toList();
    final selectedId = uniqueIds[categoryIndex];

    return _products.where((p) => p.categoryId == selectedId).toList();
  }

  void clearCart() {
    _cartItems.clear();
    _currentRestaurantId = null;
    _deliveryFee = 0;
    _saveCartToPrefs();
    emit(RestaurantDetailsCartUpdated());
  }

  String getCategoryName(String categoryId) {
    return _categoriesMap[categoryId] ?? categoryId;
  }
}
