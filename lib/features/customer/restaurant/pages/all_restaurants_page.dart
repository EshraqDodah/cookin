// features/customer/restaurants/pages/all_restaurants_page.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/customer/restaurant/cubit/all_restaurants_cubit.dart';
import 'package:cookin/features/customer/restaurant/pages/restaurant_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllRestaurantsPage extends StatefulWidget {
  const AllRestaurantsPage({super.key});

  @override
  State<AllRestaurantsPage> createState() => _AllRestaurantsPageState();
}

class _AllRestaurantsPageState extends State<AllRestaurantsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Restaurant> _filteredRestaurants = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterRestaurants);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterRestaurants);
    _searchController.dispose();
    super.dispose();
  }

  void _filterRestaurants() {
    final query = _searchController.text.toLowerCase().trim();
    final state = context.read<AllRestaurantsCubit>().state;

    if (state is AllRestaurantsLoaded) {
      setState(() {
        if (query.isEmpty) {
          _filteredRestaurants = state.restaurants;
        } else {
          _filteredRestaurants = state.restaurants.where((restaurant) {
            return restaurant.name.toLowerCase().contains(query) ||
                (restaurant.description?.toLowerCase().contains(query) ??
                    false);
          }).toList();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AllRestaurantsCubit()..loadAllRestaurants(),
      child: BlocBuilder<AllRestaurantsCubit, AllRestaurantsState>(
        builder: (context, state) {
          if (state is AllRestaurantsLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is AllRestaurantsError) {
            return Scaffold(body: Center(child: Text(state.message)));
          }

          if (state is AllRestaurantsLoaded) {
            if (_searchController.text.isEmpty &&
                _filteredRestaurants.isEmpty) {
              _filteredRestaurants = state.restaurants;
            }

            final restaurants = _filteredRestaurants;

            return Scaffold(
              backgroundColor: const Color(0xFFF7F8F9),
              body: SafeArea(
                child: Column(
                  children: [
                    /// HEADER
                    Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(50.r),
                            child: Container(
                              width: 45.w,
                              height: 45.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(50.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 20.sp,
                                color: AppColors.textColor,
                              ),
                            ),
                          ),
                          SizedBox(width: 18.w),
                          Text(
                            "All Restaurants",
                            style: TextStyle(
                              fontSize: 22.sp,
                              color: AppColors.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// SEARCH BAR
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Container(
                        height: 56.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: "Search restaurants...",
                            hintStyle: TextStyle(
                              color: const Color(0xff9E9E9E),
                              fontSize: 14.sp,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: AppColors.primaryColor,
                              size: 22.sp,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 16.h,
                              horizontal: 16.w,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// RESULTS COUNT
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        "${restaurants.length} restaurant${restaurants.length != 1 ? 's' : ''} found",
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),

                    SizedBox(height: 12.h),

                    /// RESTAURANTS LIST
                    Expanded(
                      child: restaurants.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal: 24.w,
                                vertical: 8.h,
                              ),
                              itemCount: restaurants.length,
                              itemBuilder: (context, index) {
                                final restaurant = restaurants[index];
                                return _buildRestaurantCard(
                                  context,
                                  restaurant,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu_outlined,
            size: 64.sp,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            "No restaurants found",
            style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade500),
          ),
          SizedBox(height: 8.h),
          Text(
            "Try searching for something else",
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantCard(BuildContext context, Restaurant restaurant) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RestaurantDetailsPage(restaurant: restaurant),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              /// Restaurant Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child:
                      restaurant.imageUrl != null &&
                          restaurant.imageUrl!.isNotEmpty
                      ? Image.network(
                          restaurant.imageUrl!,
                          width: 80.w,
                          height: 80.w,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.restaurant,
                            size: 40.sp,
                            color: Colors.grey.shade400,
                          ),
                        )
                      : Icon(
                          Icons.restaurant,
                          size: 40.sp,
                          color: Colors.grey.shade400,
                        ),
                ),
              ),
              SizedBox(width: 16.w),

              /// Restaurant Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      restaurant.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(Icons.star, size: 14.sp, color: Colors.amber),
                        SizedBox(width: 4.w),
                        Text(
                          (restaurant.rating ?? 0).toString(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textColor,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(
                          Icons.delivery_dining,
                          size: 14.sp,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          restaurant.deliveryFee == "0" ||
                                  restaurant.deliveryFee.isEmpty
                              ? "Free"
                              : "\$${restaurant.deliveryFee}",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(
                          Icons.access_time,
                          size: 14.sp,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "${restaurant.deliveryTime} min",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
