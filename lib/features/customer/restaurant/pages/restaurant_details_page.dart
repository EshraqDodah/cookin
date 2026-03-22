// features/customer/restaurant/pages/restaurant_details_page.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/customer/restaurant/cubit/restaurant_details_cubit.dart';
import 'package:cookin/features/customer/restaurant/widgets/cart_button.dart';
import 'package:cookin/features/customer/restaurant/widgets/category_tabs.dart';
import 'package:cookin/features/customer/restaurant/widgets/dish_item_card.dart';
import 'package:cookin/features/customer/restaurant/widgets/restaurant_header.dart';
import 'package:cookin/features/customer/restaurant/widgets/restaurant_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RestaurantDetailsPage extends StatefulWidget {
  final Restaurant restaurant;

  const RestaurantDetailsPage({super.key, required this.restaurant});

  @override
  State<RestaurantDetailsPage> createState() => _RestaurantDetailsPageState();
}

class _RestaurantDetailsPageState extends State<RestaurantDetailsPage> {
  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final cubit = context.read<RestaurantDetailsCubit>();
      cubit.loadProducts(
        widget.restaurant.id!,
        deliveryFee: double.tryParse(widget.restaurant.deliveryFee) ?? 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantDetailsCubit, RestaurantDetailsState>(
      builder: (context, state) {
        final cubit = context.read<RestaurantDetailsCubit>();

        if (state is RestaurantDetailsLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is RestaurantDetailsError) {
          return _buildErrorWidget(cubit, state); // ✅ تمرير state
        }

        if (state is RestaurantDetailsLoaded ||
            state is RestaurantDetailsCartUpdated) {
          final products = cubit.products;
          final categories = cubit.categories;

          if (products.isEmpty) {
            return _buildEmptyWidget();
          }

          final filteredProducts = cubit.getProductsByCategory(
            _selectedCategoryIndex,
          );

          return Scaffold(
            backgroundColor: AppColors.whiteColor,
            body: Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    RestaurantHeader(
                      imageUrl: widget.restaurant.imageUrl ?? '',
                      name: widget.restaurant.name,
                    ),
                    RestaurantInfo(restaurant: widget.restaurant),
                    if (categories.isNotEmpty)
                      CategoryTabs(
                        categories: categories,
                        selectedIndex: _selectedCategoryIndex,
                        onTap: (index) =>
                            setState(() => _selectedCategoryIndex = index),
                      ),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 16.h,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = filteredProducts[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: DishItemCard(
                              productId: product.id,
                              image: product.imageUrl,
                              name: product.name,
                              description: product.description,
                              price: product.price,
                              quantity: cubit.getProductQuantity(product.id),
                              categoryId: product.categoryId,
                              onAdd: () => cubit.addToCart(product.id),
                              onRemove: () => cubit.removeFromCart(product.id),
                            ),
                          );
                        }, childCount: filteredProducts.length),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
                CartButton(
                  totalItems: cubit.totalItems,
                  totalPrice: cubit.subtotal,
                ),
              ],
            ),
          );
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  // ✅ إضافة state كمعامل
  Widget _buildErrorWidget(
    RestaurantDetailsCubit cubit,
    RestaurantDetailsError state,
  ) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              'An error occurred',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                state.message, // ✅ الآن state معرف
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: Colors.grey),
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                cubit.loadProducts(
                  widget.restaurant.id ?? '', // ✅ إضافة ?? ''
                  deliveryFee:
                      double.tryParse(widget.restaurant.deliveryFee) ?? 0,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(fontSize: 14.sp, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu_outlined,
              size: 64.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 16.h),
            Text(
              'No products available',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
