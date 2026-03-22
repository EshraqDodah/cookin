// features/customer/order/pages/order_details_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:cookin/features/customer/order/widgets/order_info_card.dart';
import 'package:cookin/features/customer/order/widgets/order_items_card.dart';
import 'package:cookin/features/customer/order/widgets/order_timeline.dart';
import 'package:cookin/features/customer/order/widgets/price_row.dart';
import 'package:cookin/features/customer/order/widgets/restaurant_header_card.dart';
import 'package:cookin/features/customer/review/models/review_model.dart';
import 'package:cookin/features/customer/review/services/review_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderDetailsPage extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final OrderService _orderService = OrderService();
  final ReviewService _reviewService = ReviewService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late OrderModel _order;
  String _restaurantName = 'Loading...';

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadRestaurantName();
  }

  Future<void> _loadRestaurantName() async {
    try {
      final doc = await _firestore
          .collection('restaurants')
          .doc(_order.restaurantId)
          .get();
      if (doc.exists && mounted) {
        setState(() => _restaurantName = doc.data()?['name'] ?? 'Restaurant');
      }
    } catch (e) {
      if (mounted) setState(() => _restaurantName = 'Restaurant');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    RestaurantHeaderCard(
                      restaurantName: _restaurantName,
                      orderId: _order.id.substring(_order.id.length - 8),
                    ),
                    SizedBox(height: 16.h),
                    OrderInfoCard(
                      createdAt: _order.createdAt,
                      paymentMethod: _order.paymentMethod,
                      address: _order.address,
                    ),
                    SizedBox(height: 16.h),
                    OrderItemsCard(items: _order.items),
                    SizedBox(height: 16.h),
                    _buildSummaryCard(),
                    SizedBox(height: 16.h),
                    OrderTimeline(
                      createdAt: _order.createdAt,
                      deliveredAt: _order.deliveredAt,
                      orderStatus: _order.orderStatus,
                    ),
                    SizedBox(height: 30.h),
                    _buildActionButtons(),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40.w,
              height: 40.w,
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
          SizedBox(width: 16.w),
          Text(
            "Order Details",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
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
            "Order Summary",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 16.h),
          PriceRow(title: "Subtotal", price: _order.subtotal),
          PriceRow(title: "Delivery Fee", price: _order.deliveryFee),
          if (_order.serviceFee > 0)
            PriceRow(title: "Service Fee", price: _order.serviceFee),
          Divider(color: Colors.grey.shade200, height: 24.h),
          PriceRow(title: "Total", price: _order.total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_order.orderStatus == 'pending' || _order.orderStatus == 'accepted') {
      return Padding(
        padding: EdgeInsets.only(bottom: 24.h),
        child: OutlinedButton(
          onPressed: _showCancelDialog,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: BorderSide(color: Colors.red.withOpacity(0.5)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.symmetric(vertical: 14.h),
            minimumSize: Size(double.infinity, 50.h),
          ),
          child: Text(
            "Cancel Order",
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (_order.orderStatus == 'completed' && !_order.isRated) {
      return Padding(
        padding: EdgeInsets.only(bottom: 24.h),
        child: ElevatedButton(
          onPressed: _showRatingDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.symmetric(vertical: 14.h),
            minimumSize: Size(double.infinity, 50.h),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, size: 18.sp, color: Colors.white),
              SizedBox(width: 8.w),
              Text(
                "Rate Order",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          "Cancel Order",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Text(
          "Are you sure you want to cancel this order?",
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "No",
              style: TextStyle(fontSize: 14.sp, color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _orderService.updateOrderStatus(_order.id, 'cancelled');
                setState(() {
                  _order = OrderModel(
                    id: _order.id,
                    userId: _order.userId,
                    restaurantId: _order.restaurantId,
                    restaurantName: _order.restaurantName,
                    customerName: _order.customerName,
                    customerPhone: _order.customerPhone,
                    address: _order.address,
                    items: _order.items,
                    subtotal: _order.subtotal,
                    deliveryFee: _order.deliveryFee,
                    serviceFee: _order.serviceFee,
                    total: _order.total,
                    paymentMethod: _order.paymentMethod,
                    orderStatus: 'cancelled',
                    createdAt: _order.createdAt,
                    isRated: _order.isRated,
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Order cancelled successfully"),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Failed to cancel order"),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              "Yes, Cancel",
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog() {
    double rating = 0;
    final TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            title: Text(
              "Rate Your Order",
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "How was your experience with $_restaurantName?",
                    style: TextStyle(fontSize: 14.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () => setStateDialog(() => rating = index + 1),
                        child: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32.sp,
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    rating > 0 ? "You rated: $rating stars" : "Tap to rate",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Write a comment (optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: EdgeInsets.all(12.w),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Later",
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (rating > 0) {
                    Navigator.pop(context);
                    await _submitRating(rating, commentController.text);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Please select a rating"),
                        backgroundColor: Colors.orange,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  "Submit",
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submitRating(double rating, String comment) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('uid') ?? '';
      final userName = prefs.getString('userName') ?? 'User';

      final review = ReviewModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        orderId: _order.id,
        userId: userId,
        restaurantId: _order.restaurantId,
        userName: userName,
        rating: rating,
        comment: comment.isNotEmpty ? comment : null,
        createdAt: DateTime.now(),
      );

      await _reviewService.addReview(review);
      await _orderService.markOrderAsRated(_order.id);

      setState(() {
        _order = OrderModel(
          id: _order.id,
          userId: _order.userId,
          restaurantId: _order.restaurantId,
          restaurantName: _order.restaurantName,
          customerName: _order.customerName,
          customerPhone: _order.customerPhone,
          address: _order.address,
          items: _order.items,
          subtotal: _order.subtotal,
          deliveryFee: _order.deliveryFee,
          serviceFee: _order.serviceFee,
          total: _order.total,
          paymentMethod: _order.paymentMethod,
          orderStatus: _order.orderStatus,
          createdAt: _order.createdAt,
          isRated: true,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Thank you for your rating!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to submit rating: $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
