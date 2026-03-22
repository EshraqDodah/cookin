import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/widgets/auth_button.dart';
import 'package:cookin/features/auth/widgets/auth_text_field.dart';
import 'package:cookin/features/customer/cart/models/cart_item_model.dart';
import 'package:cookin/features/customer/home/pages/location_selection_page.dart';
import 'package:cookin/features/customer/order/pages/checkout_page.dart';
import 'package:cookin/features/customer/restaurant/cubit/restaurant_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<String> _getAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_address') ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantDetailsCubit, RestaurantDetailsState>(
      builder: (context, state) {
        final cubit = context.read<RestaurantDetailsCubit>();
        final cartItems = cubit.cartItems;
        final subtotal = cubit.subtotal;
        final deliveryFee = cubit.deliveryFee;
        final totalPrice = cubit.totalPrice;
        final totalItems = cubit.totalItems;

        // Handle loading state
        if (state is RestaurantDetailsLoading) {
          return const Scaffold(
            backgroundColor: Color(0xff121223),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Handle error state
        if (state is RestaurantDetailsError) {
          return Scaffold(
            backgroundColor: const Color(0xff121223),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
                  SizedBox(height: 16.h),
                  Text(
                    'Error loading cart',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Check if cart is empty
        if (cartItems.isEmpty) {
          return _buildEmptyCart(context);
        }

        return _buildCartContent(
          context,
          cubit,
          cartItems,
          subtotal,
          deliveryFee,
          totalPrice,
          totalItems,
        );
      },
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff121223),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(50.r),
                    child: Container(
                      width: 45.w,
                      height: 45.w,
                      decoration: const BoxDecoration(
                        color: Color(0xff2B2F46),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 18.w),
                  Text(
                    "Cart",
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            /// EMPTY CART MESSAGE
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 80.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        "Your cart is empty",
                        style: TextStyle(
                          fontSize: 18.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "Add some items from the restaurant",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          "Browse Menu",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContent(
    BuildContext context,
    RestaurantDetailsCubit cubit,
    List<CartItemModel> cartItems,
    double subtotal,
    double deliveryFee,
    double totalPrice,
    int totalItems,
  ) {
    return Scaffold(
      backgroundColor: const Color(0xff121223),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(50.r),
                    child: Container(
                      width: 45.w,
                      height: 45.w,
                      decoration: const BoxDecoration(
                        color: Color(0xff2B2F46),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 18.w),
                  Text(
                    "Cart",
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      _showClearCartDialog(context, cubit);
                    },
                    child: Text(
                      "CLEAR",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// CART ITEMS LIST
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                itemCount: cartItems.length,
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  final categoryName = cubit.getCategoryName(item.categoryId);
                  return _buildCartItem(context, cubit, item, categoryName);
                },
              ),
            ),

            /// BOTTOM SECTION
            _buildBottomSection(
              context,
              cubit,
              subtotal,
              deliveryFee,
              totalPrice,
              totalItems,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    RestaurantDetailsCubit cubit,
    CartItemModel item,
    String categoryName,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff23263C),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// PRODUCT IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  color: const Color(0xff2B2F46),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: item.imageUrl.isNotEmpty
                    ? Image.network(
                        item.imageUrl,
                        width: 80.w,
                        height: 80.w,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.fastfood,
                            size: 40.sp,
                            color: Colors.grey.shade600,
                          );
                        },
                      )
                    : Icon(
                        Icons.fastfood,
                        size: 40.sp,
                        color: Colors.grey.shade600,
                      ),
              ),
            ),

            SizedBox(width: 16.w),

            /// ITEM INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    categoryName,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xff7B7E9D),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${item.total.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),

                      /// QUANTITY CONTROLLER
                      Container(
                        width: 100.w,
                        height: 36.h,
                        decoration: BoxDecoration(
                          color: const Color(0xff2B2F46),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            GestureDetector(
                              onTap: () => cubit.removeFromCart(item.productId),
                              child: Container(
                                width: 28.w,
                                height: 28.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xff3D405B),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.remove,
                                  size: 18.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              "${item.quantity}",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => cubit.addToCart(item.productId),
                              child: Container(
                                width: 28.w,
                                height: 28.w,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 18.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection(
    BuildContext context,
    RestaurantDetailsCubit cubit,
    double subtotal,
    double deliveryFee,
    double totalPrice,
    int totalItems,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// DELIVERY ADDRESS TITLE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "DELIVERY ADDRESS",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xffA0A5BA),
                  fontWeight: FontWeight.w600,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LocationSelectionPage(),
                    ),
                  );
                },
                child: Text(
                  "EDIT",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          /// ✅ ADDRESS FIELD - قراءة من SharedPreferences
          FutureBuilder<String>(
            future: _getAddress(),
            builder: (context, snapshot) {
              final address = snapshot.data ?? '';
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xffF5F5F5),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: AuthTextField(
                  hintText: "Delivery Address",
                  prefixIcon: Icons.location_on_outlined,
                  controller: TextEditingController(text: address),
                  enabled: false,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter delivery address";
                    }
                    return null;
                  },
                ),
              );
            },
          ),

          SizedBox(height: 20.h),

          /// DIVIDER
          Divider(color: const Color(0xffEEEEEE), thickness: 1.h),

          SizedBox(height: 16.h),

          /// ORDER SUMMARY
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Subtotal ($totalItems items)",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xffA0A5BA),
                ),
              ),
              Text(
                "\$${subtotal.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          /// DELIVERY FEE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Delivery Fee",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xffA0A5BA),
                ),
              ),
              Text(
                deliveryFee > 0
                    ? "\$${deliveryFee.toStringAsFixed(2)}"
                    : "Free",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: deliveryFee > 0 ? AppColors.textColor : Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          /// TOTAL PRICE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "TOTAL",
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xffA0A5BA),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "\$${totalPrice.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          /// PLACE ORDER BUTTON
          AuthButton(
            text: "PLACE ORDER",
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              final address = prefs.getString('user_address') ?? '';

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CheckoutPage(
                    subtotal: subtotal,
                    deliveryFee: deliveryFee,
                    total: totalPrice,
                    address: address,
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  void _showClearCartDialog(
    BuildContext context,
    RestaurantDetailsCubit cubit,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          "Clear Cart",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to clear all items from your cart?",
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(fontSize: 14.sp, color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              cubit.clearCart();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              "Clear",
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// features/customer/cart/pages/cart_page.dart
// features/customer/cart/pages/cart_page.dart
// import 'package:cookin/core/constants/app_colors.dart';
// import 'package:cookin/features/auth/widgets/auth_button.dart';
// import 'package:cookin/features/auth/widgets/auth_text_field.dart';
// import 'package:cookin/features/customer/cart/models/cart_item_model.dart';
// import 'package:cookin/features/customer/home/pages/location_selection_page.dart';
// import 'package:cookin/features/customer/order/pages/checkout_page.dart';
// import 'package:cookin/features/customer/restaurant/cubit/restaurant_details_cubit.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class CartPage extends StatelessWidget {
//   const CartPage({super.key});
//
//   Future<String> _getAddress() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('user_address') ?? '';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<RestaurantDetailsCubit, RestaurantDetailsState>(
//       builder: (context, state) {
//         final cubit = context.read<RestaurantDetailsCubit>();
//         final cartItems = cubit.cartItems;
//         final subtotal = cubit.subtotal;
//         final deliveryFee = cubit.deliveryFee;
//         final totalPrice = cubit.totalPrice;
//         final totalItems = cubit.totalItems;
//
//         if (state is RestaurantDetailsLoading) {
//           return const Scaffold(
//             backgroundColor: Color(0xff121223),
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//
//         if (state is RestaurantDetailsError) {
//           return _buildErrorState(state.message);
//         }
//
//         if (cartItems.isEmpty) {
//           return _buildEmptyCart(context);
//         }
//
//         return _buildCartContent(
//           context,
//           cubit,
//           cartItems,
//           subtotal,
//           deliveryFee,
//           totalPrice,
//           totalItems,
//         );
//       },
//     );
//   }
//
//   Widget _buildErrorState(String message) {
//     return Scaffold(
//       backgroundColor: const Color(0xff121223),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
//             SizedBox(height: 16.h),
//             Text(
//               'Error loading cart',
//               style: TextStyle(
//                 fontSize: 18.sp,
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 8.h),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 32.w),
//               child: Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 14.sp, color: Colors.grey),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyCart(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xff121223),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildHeader(context, showClearButton: false),
//             Expanded(
//               child: Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(24.w),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.shopping_cart_outlined,
//                         size: 80.sp,
//                         color: Colors.grey.shade600,
//                       ),
//                       SizedBox(height: 16.h),
//                       Text(
//                         "Your cart is empty",
//                         style: TextStyle(
//                           fontSize: 18.sp,
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       SizedBox(height: 8.h),
//                       Text(
//                         "Add some items from the restaurant",
//                         style: TextStyle(
//                           fontSize: 14.sp,
//                           color: Colors.grey.shade400,
//                         ),
//                       ),
//                       SizedBox(height: 24.h),
//                       ElevatedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.primaryColor,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12.r),
//                           ),
//                         ),
//                         child: Text(
//                           "Browse Menu",
//                           style: TextStyle(
//                             fontSize: 14.sp,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCartContent(
//     BuildContext context,
//     RestaurantDetailsCubit cubit,
//     List<CartItemModel> cartItems,
//     double subtotal,
//     double deliveryFee,
//     double totalPrice,
//     int totalItems,
//   ) {
//     return Scaffold(
//       backgroundColor: const Color(0xff121223),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildHeader(
//               context,
//               onClear: () => _showClearCartDialog(context, cubit),
//             ),
//             _buildCartItemsList(context, cubit, cartItems),
//             _buildBottomSection(
//               context,
//               subtotal,
//               deliveryFee,
//               totalPrice,
//               totalItems,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader(
//     BuildContext context, {
//     VoidCallback? onClear,
//     bool showClearButton = true,
//   }) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
//       child: Row(
//         children: [
//           InkWell(
//             onTap: () => Navigator.pop(context),
//             borderRadius: BorderRadius.circular(50.r),
//             child: Container(
//               width: 45.w,
//               height: 45.w,
//               decoration: const BoxDecoration(
//                 color: Color(0xff2B2F46),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.arrow_back_ios_new_rounded,
//                 size: 20.sp,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           SizedBox(width: 18.w),
//           Text(
//             "Cart",
//             style: TextStyle(
//               fontSize: 18.sp,
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const Spacer(),
//           if (showClearButton && onClear != null)
//             TextButton(
//               onPressed: onClear,
//               child: Text(
//                 "CLEAR",
//                 style: TextStyle(fontSize: 14.sp, color: Colors.red.shade400),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCartItemsList(
//     BuildContext context,
//     RestaurantDetailsCubit cubit,
//     List<CartItemModel> cartItems,
//   ) {
//     return Expanded(
//       child: ListView.separated(
//         padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
//         itemCount: cartItems.length,
//         separatorBuilder: (_, __) => SizedBox(height: 16.h),
//         itemBuilder: (context, index) {
//           final item = cartItems[index];
//           final categoryName = cubit.getCategoryName(item.categoryId);
//           return _buildCartItem(context, cubit, item, categoryName);
//         },
//       ),
//     );
//   }
//
//   Widget _buildCartItem(
//     BuildContext context,
//     RestaurantDetailsCubit cubit,
//     CartItemModel item,
//     String categoryName,
//   ) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xff23263C),
//         borderRadius: BorderRadius.circular(16.r),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12.w),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(12.r),
//               child: Container(
//                 width: 80.w,
//                 height: 80.w,
//                 decoration: BoxDecoration(
//                   color: const Color(0xff2B2F46),
//                   borderRadius: BorderRadius.circular(12.r),
//                 ),
//                 child: item.imageUrl.isNotEmpty
//                     ? Image.network(
//                         item.imageUrl,
//                         width: 80.w,
//                         height: 80.w,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Icon(
//                           Icons.fastfood,
//                           size: 40.sp,
//                           color: Colors.grey.shade600,
//                         ),
//                       )
//                     : Icon(
//                         Icons.fastfood,
//                         size: 40.sp,
//                         color: Colors.grey.shade600,
//                       ),
//               ),
//             ),
//             SizedBox(width: 16.w),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     item.name,
//                     style: TextStyle(
//                       fontSize: 16.sp,
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   SizedBox(height: 4.h),
//                   Text(
//                     categoryName,
//                     style: TextStyle(
//                       fontSize: 12.sp,
//                       color: const Color(0xff7B7E9D),
//                     ),
//                   ),
//                   SizedBox(height: 8.h),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         "\$${item.total.toStringAsFixed(2)}",
//                         style: TextStyle(
//                           fontSize: 18.sp,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.primaryColor,
//                         ),
//                       ),
//                       Container(
//                         width: 100.w,
//                         height: 36.h,
//                         decoration: BoxDecoration(
//                           color: const Color(0xff2B2F46),
//                           borderRadius: BorderRadius.circular(18.r),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                           children: [
//                             GestureDetector(
//                               onTap: () => cubit.removeFromCart(item.productId),
//                               child: Container(
//                                 width: 28.w,
//                                 height: 28.w,
//                                 decoration: const BoxDecoration(
//                                   color: Color(0xff3D405B),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   Icons.remove,
//                                   size: 18.sp,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                             Text(
//                               "${item.quantity}",
//                               style: TextStyle(
//                                 fontSize: 14.sp,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             GestureDetector(
//                               onTap: () => cubit.addToCart(item.productId),
//                               child: Container(
//                                 width: 28.w,
//                                 height: 28.w,
//                                 decoration: BoxDecoration(
//                                   color: AppColors.primaryColor,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   Icons.add,
//                                   size: 18.sp,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBottomSection(
//     BuildContext context,
//     double subtotal,
//     double deliveryFee,
//     double totalPrice,
//     int totalItems,
//   ) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, -5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildDeliveryAddressSection(context),
//           SizedBox(height: 20.h),
//           const Divider(color: Color(0xffEEEEEE), thickness: 1),
//           SizedBox(height: 16.h),
//           _buildOrderSummary(subtotal, deliveryFee, totalPrice, totalItems),
//           SizedBox(height: 24.h),
//           _buildPlaceOrderButton(context, subtotal, deliveryFee, totalPrice),
//           SizedBox(height: 8.h),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDeliveryAddressSection(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               "DELIVERY ADDRESS",
//               style: TextStyle(
//                 fontSize: 14.sp,
//                 color: const Color(0xffA0A5BA),
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             InkWell(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => const LocationSelectionPage(),
//                   ),
//                 );
//               },
//               child: Text(
//                 "EDIT",
//                 style: TextStyle(
//                   fontSize: 14.sp,
//                   color: AppColors.primaryColor,
//                   fontWeight: FontWeight.w600,
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 12.h),
//         FutureBuilder<String>(
//           future: _getAddress(),
//           builder: (context, snapshot) {
//             final address = snapshot.data ?? '';
//             return Container(
//               decoration: BoxDecoration(
//                 color: const Color(0xffF5F5F5),
//                 borderRadius: BorderRadius.circular(12.r),
//               ),
//               child: AuthTextField(
//                 hintText: "Delivery Address",
//                 prefixIcon: Icons.location_on_outlined,
//                 controller: TextEditingController(text: address),
//                 enabled: false,
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildOrderSummary(
//     double subtotal,
//     double deliveryFee,
//     double totalPrice,
//     int totalItems,
//   ) {
//     return Column(
//       children: [
//         _buildSummaryRow(
//           "Subtotal ($totalItems items)",
//           "\$${subtotal.toStringAsFixed(2)}",
//         ),
//         SizedBox(height: 12.h),
//         _buildSummaryRow(
//           "Delivery Fee",
//           deliveryFee > 0 ? "\$${deliveryFee.toStringAsFixed(2)}" : "Free",
//           deliveryFee > 0 ? null : Colors.green,
//         ),
//         SizedBox(height: 12.h),
//         const Divider(color: Color(0xffEEEEEE), thickness: 1),
//         SizedBox(height: 12.h),
//         _buildTotalRow("TOTAL", "\$${totalPrice.toStringAsFixed(2)}"),
//       ],
//     );
//   }
//
//   Widget _buildSummaryRow(String title, String value, [Color? color]) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 14.sp,
//             color: const Color(0xffA0A5BA),
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 14.sp,
//             fontWeight: FontWeight.w500,
//             color: color ?? AppColors.textColor,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTotalRow(String title, String value) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 16.sp,
//             color: AppColors.textColor,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 24.sp,
//             fontWeight: FontWeight.bold,
//             color: AppColors.primaryColor,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildPlaceOrderButton(
//     BuildContext context,
//     double subtotal,
//     double deliveryFee,
//     double totalPrice,
//   ) {
//     return AuthButton(
//       text: "PLACE ORDER",
//       onPressed: () async {
//         final prefs = await SharedPreferences.getInstance();
//         final address = prefs.getString('user_address') ?? '';
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => CheckoutPage(
//               subtotal: subtotal,
//               deliveryFee: deliveryFee,
//               total: totalPrice,
//               address: address,
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   void _showClearCartDialog(
//     BuildContext context,
//     RestaurantDetailsCubit cubit,
//   ) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20.r),
//         ),
//         title: Text(
//           "Clear Cart",
//           style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
//         ),
//         content: Text(
//           "Are you sure you want to clear all items from your cart?",
//           style: TextStyle(fontSize: 14.sp),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               "Cancel",
//               style: TextStyle(fontSize: 14.sp, color: Colors.grey),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               cubit.clearCart();
//               Navigator.pop(context);
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red.shade400,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12.r),
//               ),
//             ),
//             child: Text(
//               "Clear",
//               style: TextStyle(fontSize: 14.sp, color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
