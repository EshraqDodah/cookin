// features/customer/restaurant/widgets/restaurant_header.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RestaurantHeader extends StatelessWidget {
  final String imageUrl;
  final String name;

  const RestaurantHeader({
    super.key,
    required this.imageUrl,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250.h,
      automaticallyImplyLeading: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final settings = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
          final collapsed = settings.currentExtent <= settings.minExtent + 10;

          return Stack(
            fit: StackFit.expand,
            children: [
              if (!collapsed)
                Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24.r),
                      bottomRight: Radius.circular(24.r),
                    ),
                  ),
                ),
              if (collapsed)
                FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: EdgeInsets.only(bottom: 16.h),
                  title: Text(
                    name,
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 15,
                left: 24.w,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back_ios_rounded,
                    size: 22.sp,
                    color: collapsed ? AppColors.textColor : Colors.white,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
