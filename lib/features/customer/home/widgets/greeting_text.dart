// features/customer/home/widgets/greeting_text.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GreetingText extends StatelessWidget {
  final String greeting;
  final String userName;

  const GreetingText({
    super.key,
    required this.greeting,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(color: AppColors.textColor, fontSize: 16.sp),
        children: [
          TextSpan(text: "$greeting, "),
          TextSpan(
            text: userName,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
          ),
          const TextSpan(
            text: " !",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
