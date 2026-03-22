// features/customer/order/widgets/order_info_card.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class OrderInfoCard extends StatelessWidget {
  final DateTime createdAt;
  final String paymentMethod;
  final String address;

  const OrderInfoCard({
    super.key,
    required this.createdAt,
    required this.paymentMethod,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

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
            "Order Information",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 16.h),
          _buildInfoRow(
            Icons.calendar_today,
            "Date",
            dateFormat.format(createdAt),
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(
            Icons.access_time,
            "Time",
            timeFormat.format(createdAt),
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(Icons.payment, "Payment Method", paymentMethod),
          SizedBox(height: 12.h),
          _buildInfoRow(
            Icons.location_on,
            "Delivery Address",
            address,
            multiline: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool multiline = false,
  }) {
    return Row(
      crossAxisAlignment: multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 18.sp, color: Colors.grey.shade500),
        SizedBox(width: 12.w),
        SizedBox(
          width: 100.w,
          child: Text(
            label,
            style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
            maxLines: multiline ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
