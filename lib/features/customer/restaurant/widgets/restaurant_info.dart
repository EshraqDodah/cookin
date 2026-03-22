// features/customer/restaurant/widgets/restaurant_info.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RestaurantInfo extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantInfo({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(
                  Icons.star_border_purple500_rounded,
                  color: AppColors.primaryColor,
                  size: 26.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  (restaurant.rating ?? 0).toString(),
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(width: 20.w),
                Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.primaryColor,
                  size: 22.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  restaurant.deliveryFee == "0"
                      ? "Free"
                      : "\$${restaurant.deliveryFee}",
                  style: TextStyle(color: AppColors.textColor, fontSize: 14.sp),
                ),
                SizedBox(width: 20.w),
                Icon(
                  Icons.access_time,
                  color: AppColors.primaryColor,
                  size: 22.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  "${restaurant.deliveryTime} min",
                  style: TextStyle(color: AppColors.textColor, fontSize: 14.sp),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              restaurant.name,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              restaurant.description,
              style: TextStyle(color: const Color(0xffA0A5BA), fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
