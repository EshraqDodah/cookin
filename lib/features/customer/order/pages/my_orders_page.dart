// features/customer/order/pages/my_orders_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/pages/order_details_page.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:cookin/features/customer/order/widgets/order_card.dart';
import 'package:cookin/features/customer/review/models/review_model.dart';
import 'package:cookin/features/customer/review/services/review_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();
  final ReviewService _reviewService = ReviewService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _allOrders = [];
  List<OrderModel> _filteredOrders = [];
  bool _isLoading = true;
  String _error = '';

  final List<String> _tabs = ['All', 'Pending', 'Accepted', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _filterOrdersByStatus(_tabController.index);
      }
    });
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<String> _getRestaurantName(String restaurantId) async {
    try {
      final doc = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .get();
      return doc.exists ? (doc.data()?['name'] ?? 'Restaurant') : 'Restaurant';
    } catch (e) {
      return 'Restaurant';
    }
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('uid') ?? '';

      if (userId.isEmpty) {
        setState(() {
          _error = 'User not found';
          _isLoading = false;
        });
        return;
      }

      final orders = await _orderService.getCustomerOrders(userId);

      setState(() {
        _allOrders = orders;
        _filterOrdersByStatus(_tabController.index);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load orders: $e';
        _isLoading = false;
      });
    }
  }

  void _filterOrdersByStatus(int index) {
    setState(() {
      switch (index) {
        case 0:
          _filteredOrders = _allOrders;
          break;
        case 1:
          _filteredOrders = _allOrders
              .where((order) => order.orderStatus == 'pending')
              .toList();
          break;
        case 2:
          _filteredOrders = _allOrders
              .where((order) => order.orderStatus == 'accepted')
              .toList();
          break;
        case 3:
          _filteredOrders = _allOrders
              .where((order) => order.orderStatus == 'completed')
              .toList();
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(
                "My Orders",
                style: TextStyle(fontSize: 22.sp, color: AppColors.textColor),
              ),
            ),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryColor,
              unselectedLabelColor: AppColors.textLightColor,
              dividerColor: Colors.grey[300],
              dividerHeight: 2.h,

              tabs: _tabs.map((tab) {
                return Tab(
                  child: Text(
                    tab,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error.isNotEmpty
                  ? _buildErrorWidget()
                  : _filteredOrders.isEmpty
                  ? _buildEmptyWidget()
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 8.h,
                      ),
                      itemCount: _filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = _filteredOrders[index];
                        return FutureBuilder<String>(
                          future: _getRestaurantName(order.restaurantId),
                          builder: (context, snapshot) {
                            final restaurantName =
                                snapshot.data ?? 'Loading...';
                            return OrderCard(
                              order: order,
                              restaurantName: restaurantName,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OrderDetailsPage(order: order),
                                  ),
                                ).then((_) => _loadOrders());
                              },
                              onCancel: () => _showCancelDialog(order),
                              onRate: () =>
                                  _showRatingDialog(order, restaurantName),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
          SizedBox(height: 16.h),
          Text(
            _error,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: _loadOrders,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              "Retry",
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80.sp, color: Colors.grey.shade400),
          SizedBox(height: 16.h),
          Text(
            "No orders found",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            "Your orders will appear here",
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(OrderModel order) {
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
                await _orderService.updateOrderStatus(order.id, 'cancelled');
                _loadOrders();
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

  void _showRatingDialog(OrderModel order, String restaurantName) {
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
                    "How was your experience with $restaurantName?",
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
                    await _submitRating(order, rating, commentController.text);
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

  Future<void> _submitRating(
    OrderModel order,
    double rating,
    String comment,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('uid') ?? '';
      final userName = prefs.getString('userName') ?? 'User';

      final review = ReviewModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        orderId: order.id,
        userId: userId,
        restaurantId: order.restaurantId,
        userName: userName,
        rating: rating,
        comment: comment.isNotEmpty ? comment : null,
        createdAt: DateTime.now(),
      );

      await _reviewService.addReview(review);
      await _orderService.markOrderAsRated(order.id);

      _loadOrders();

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
