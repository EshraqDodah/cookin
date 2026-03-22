// features/chef/orders/pages/orders_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/orders/pages/order_invoice_page.dart';
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final OrderService _orderService = OrderService();

  Map<String, List<OrderModel>> orders = {
    'pending': [],
    'accepted': [],
    'completed': [],
    'rejected': [],
    'cancelled': [], // ✅ إضافة حالة cancelled
  };

  bool _isLoading = true;
  String _restaurantId = '';

  final List<String> tabs = [
    "Pending",
    "Accepted",
    "Completed",
    "Rejected",
    "Cancelled", // ✅ إضافة تبويب cancelled
  ];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: tabs.length, vsync: this);
    _initRestaurant();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  Future<void> _initRestaurant() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final restaurantSnapshot = await FirebaseFirestore.instance
          .collection('restaurants')
          .where('ownerId', isEqualTo: currentUser.uid)
          .limit(1)
          .get();

      if (restaurantSnapshot.docs.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final restaurantId = restaurantSnapshot.docs.first.id;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('restaurantId', restaurantId);

      setState(() {
        _restaurantId = restaurantId;
      });

      await _loadOrders(restaurantId);
    } catch (e) {
      print('Error initializing restaurant: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOrders(String restaurantId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final allOrders = await _orderService.getRestaurantOrders(restaurantId);

      final Map<String, List<OrderModel>> categorized = {
        'pending': [],
        'accepted': [],
        'completed': [],
        'rejected': [],
        'cancelled': [], // ✅ إضافة cancelled
      };

      for (var order in allOrders) {
        switch (order.orderStatus.toLowerCase()) {
          case 'pending':
            categorized['pending']!.add(order);
            break;
          case 'accepted':
            categorized['accepted']!.add(order);
            break;
          case 'completed':
            categorized['completed']!.add(order);
            break;
          case 'rejected':
            categorized['rejected']!.add(order);
            break;
          case 'cancelled': // ✅ إضافة cancelled
            categorized['cancelled']!.add(order);
            break;
        }
      }

      setState(() {
        orders = categorized;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error loading orders: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// TITLE
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(
                "Orders",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
            ),

            /// TAB BAR
            TabBar(
              controller: tabController,
              labelColor: AppColors.primaryColor,
              unselectedLabelColor: AppColors.textColor,
              indicatorColor: AppColors.primaryColor,
              isScrollable: true,
              // ✅ جعل التبويبات قابلة للتمرير
              tabs: tabs.map((e) => Tab(text: e)).toList(),
            ),

            SizedBox(height: 10.h),

            /// CONTENT
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: tabController,
                      children: [
                        _buildList(orders['pending'] ?? [], 'pending'),
                        _buildList(orders['accepted'] ?? [], 'accepted'),
                        _buildList(orders['completed'] ?? [], 'completed'),
                        _buildList(orders['rejected'] ?? [], 'rejected'),
                        _buildList(orders['cancelled'] ?? [], 'cancelled'),
                        // ✅ إضافة cancelled
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<OrderModel> orders, String status) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              _getEmptyMessage(status),
              style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(24.w),
      itemCount: orders.length,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final order = orders[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderInvoicePage(
                  orderId: order.id,
                  order: order,
                  onStatusChanged: () {
                    _loadOrders(_restaurantId);
                  },
                ),
              ),
            );
          },
          child: OrderCard(order: order, status: status),
        );
      },
    );
  }

  String _getEmptyMessage(String status) {
    switch (status) {
      case 'pending':
        return "No pending orders";
      case 'accepted':
        return "No accepted orders";
      case 'completed':
        return "No completed orders";
      case 'rejected':
        return "No rejected orders";
      case 'cancelled':
        return "No cancelled orders";
      default:
        return "No orders";
    }
  }
}

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final String status;

  const OrderCard({super.key, required this.order, required this.status});

  @override
  Widget build(BuildContext context) {
    final itemCount = order.items.length;

    Color statusColor;
    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'accepted':
        statusColor = Colors.green;
        break;
      case 'completed':
        statusColor = Colors.blue;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      case 'cancelled': // ✅ إضافة لون للحالة cancelled
        statusColor = Colors.redAccent;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xffF6F6F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xffE5E5E5), width: 2),
      ),
      child: Row(
        children: [
          /// ICON
          Container(
            width: 45.w,
            height: 45.w,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xffE5E5E5), width: 2),
            ),
            child: Icon(Icons.receipt_long, color: statusColor, size: 20.sp),
          ),

          SizedBox(width: 12.w),

          /// INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order #${order.id.substring(order.id.length - 8)}",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "$itemCount ${itemCount == 1 ? 'item' : 'items'}",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xff9C9BA6),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "\$${order.total.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          /// STATUS
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(width: 8.w),

          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.textColor,
          ),
        ],
      ),
    );
  }
}
