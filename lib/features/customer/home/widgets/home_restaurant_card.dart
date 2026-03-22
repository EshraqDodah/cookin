// features/customer/home/widgets/restaurant_card.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeRestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final String categoryNames;

  const HomeRestaurantCard({
    super.key,
    required this.restaurant,
    required this.categoryNames,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 140.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            image: DecorationImage(
              image: NetworkImage(restaurant.imageUrl ?? ''),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          restaurant.name,
          style: TextStyle(color: AppColors.textColor, fontSize: 20.sp),
        ),
        SizedBox(height: 5.h),
        Text(
          categoryNames.isNotEmpty ? categoryNames : "No categories",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: const Color(0xffA0A5BA), fontSize: 14.sp),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Icon(
              Icons.star_border_purple500_rounded,
              color: AppColors.primaryColor,
              size: 26.sp,
            ),
            SizedBox(width: 3.w),
            Text(
              (restaurant.rating ?? 0).toString(),
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 24.w),
            Icon(
              Icons.local_shipping,
              size: 26.sp,
              color: AppColors.primaryColor,
            ),
            SizedBox(width: 9.w),
            Text(
              restaurant.deliveryFee,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textColor),
            ),
            SizedBox(width: 24.w),
            Icon(Icons.access_time, size: 26.sp, color: AppColors.primaryColor),
            SizedBox(width: 9.w),
            Text(
              "${restaurant.deliveryTime} min",
              style: TextStyle(fontSize: 14.sp, color: AppColors.textColor),
            ),
          ],
        ),
        SizedBox(height: 28.h),
      ],
    );
  }
}
