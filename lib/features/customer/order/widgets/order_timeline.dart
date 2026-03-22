// features/customer/order/widgets/order_timeline.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class OrderTimeline extends StatelessWidget {
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final String orderStatus;

  const OrderTimeline({
    super.key,
    required this.createdAt,
    this.deliveredAt,
    required this.orderStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Timeline",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 16.h),
          _buildTimelineStep("Order Placed", createdAt, true),
          _buildTimelineStep(
            "Order Accepted",
            orderStatus == 'accepted' || orderStatus == 'completed'
                ? createdAt.add(const Duration(minutes: 5))
                : null,
            orderStatus == 'accepted' || orderStatus == 'completed',
          ),
          _buildTimelineStep(
            "Preparing",
            orderStatus == 'completed'
                ? createdAt.add(const Duration(minutes: 20))
                : null,
            orderStatus == 'completed',
          ),
          _buildTimelineStep(
            "Delivered",
            deliveredAt,
            orderStatus == 'completed',
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    String title,
    DateTime? dateTime,
    bool isCompleted,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.primaryColor.withOpacity(0.1)
                  : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_circle : Icons.pending,
              size: 16.sp,
              color: isCompleted
                  ? AppColors.primaryColor
                  : Colors.grey.shade400,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: isCompleted
                        ? AppColors.textColor
                        : Colors.grey.shade500,
                  ),
                ),
                if (dateTime != null)
                  Text(
                    DateFormat('hh:mm a').format(dateTime),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
              ],
            ),
          ),
          if (isCompleted)
            Icon(
              Icons.check_circle,
              size: 16.sp,
              color: AppColors.primaryColor,
            ),
        ],
      ),
    );
  }
}
