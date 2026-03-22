// features/customer/order/widgets/customer_info_card.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomerInfoCard extends StatelessWidget {
  final String name;
  final String phone;
  final String address;

  const CustomerInfoCard({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xffF6F6F6),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow(Icons.person_outline, name),
          SizedBox(height: 12.h),
          _buildRow(Icons.phone_outlined, phone),
          SizedBox(height: 12.h),
          _buildRow(Icons.location_on_outlined, address, multiline: true),
        ],
      ),
    );
  }

  Widget _buildRow(IconData icon, String value, {bool multiline = false}) {
    return Row(
      crossAxisAlignment: multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.primaryColor, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.textColor,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
            maxLines: multiline ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
