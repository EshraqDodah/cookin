import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/pages/login_page.dart';
import 'package:cookin/features/auth/services/auth_service.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final OrderService _orderService = OrderService();

  String _restaurantId = '';
  String _restaurantName = '';
  String _restaurantLocation = '';

  int _runningOrders = 0;
  int _pendingOrders = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0;
  int _totalCustomers = 0;
  int _totalMenuItems = 0;
  double _averageRating = 0;
  int _totalReviews = 0;

  List<Map<String, dynamic>> _popularItems = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final restaurantId = prefs.getString('restaurantId') ?? '';

      if (restaurantId.isEmpty) {
        await _initRestaurant();
      } else {
        _restaurantId = restaurantId;
        await _fetchRestaurantData();
      }
    } catch (e) {
      print('Error loading dashboard: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _initRestaurant() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final restaurantSnapshot = await FirebaseFirestore.instance
          .collection('restaurants')
          .where('ownerId', isEqualTo: currentUser.uid)
          .limit(1)
          .get();

      if (restaurantSnapshot.docs.isEmpty) return;

      _restaurantId = restaurantSnapshot.docs.first.id;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('restaurantId', _restaurantId);

      await _fetchRestaurantData();
    } catch (e) {
      print('Error initializing restaurant: $e');
    }
  }

  Future<void> _fetchRestaurantData() async {
    try {
      final restaurantDoc = await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(_restaurantId)
          .get();

      if (restaurantDoc.exists) {
        final data = restaurantDoc.data();
        _restaurantName = data?['name'] ?? 'Restaurant';
        _restaurantLocation = data?['location'] ?? 'Location';
      }

      final allOrders = await _orderService.getRestaurantOrders(_restaurantId);

      _totalOrders = allOrders.length;

      _totalRevenue = allOrders
          .where(
            (order) =>
                order.orderStatus == 'completed' ||
                order.orderStatus == 'accepted',
          )
          .fold(0, (sum, order) => sum + order.subtotal); // ✅ subtotal فقط

      _runningOrders = allOrders
          .where((order) => order.orderStatus == 'accepted')
          .length;

      _pendingOrders = allOrders
          .where((order) => order.orderStatus == 'pending')
          .length;

      final uniqueCustomers = allOrders.map((order) => order.userId).toSet();
      _totalCustomers = uniqueCustomers.length;

      final productsSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('restaurantId', isEqualTo: _restaurantId)
          .get();
      _totalMenuItems = productsSnapshot.docs.length;

      final Map<String, Map<String, dynamic>> productsMap = {};
      for (var doc in productsSnapshot.docs) {
        final data = doc.data();
        productsMap[data['name'] ?? ''] = {
          'imageUrl': data['imageUrl'] ?? '',
          'price': data['price'] ?? 0,
        };
      }

      final reviewsSnapshot = await FirebaseFirestore.instance
          .collection('reviews')
          .where('restaurantId', isEqualTo: _restaurantId)
          .get();

      _totalReviews = reviewsSnapshot.docs.length;
      if (_totalReviews > 0) {
        double totalRating = 0;
        for (var doc in reviewsSnapshot.docs) {
          totalRating += (doc.data()['rating'] ?? 0).toDouble();
        }
        _averageRating = totalRating / _totalReviews;
      } else {
        _averageRating = 0;
      }

      final Map<String, int> productCount = {};
      for (var order in allOrders) {
        for (var item in order.items) {
          productCount[item.name] =
              (productCount[item.name] ?? 0) + item.quantity;
        }
      }

      final sortedProducts = productCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      _popularItems = sortedProducts.take(3).map((entry) {
        final productName = entry.key;
        final productData = productsMap[productName] ?? {};
        return {
          'name': productName,
          'count': entry.value,
          'imageUrl': productData['imageUrl'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error fetching restaurant data: $e');
    }
  }

  Future<void> logout(BuildContext context) async {
    await AuthService().logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('restaurantId');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage(appRole: 'chef')),
    );
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),

                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  logout(context);
                                },
                                child: Container(
                                  width: 50.r,
                                  height: 50.r,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.login_outlined,
                                    size: 22.sp,
                                  ),
                                ),
                              ),
                              SizedBox(width: 18.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'LOCATION',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    _restaurantLocation,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      /// ORDER CARDS
                      Row(
                        children: [
                          Expanded(
                            child: _buildOrderCard(
                              "$_runningOrders",
                              "RUNNING ORDERS",
                              AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: _buildOrderCard(
                              "$_pendingOrders",
                              "ORDER REQUEST",
                              Colors.red,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20.h),

                      /// GENERAL STATISTICS
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "General Statistics",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textColor,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    "Total Orders",
                                    "$_totalOrders",
                                    Icons.shopping_bag_outlined,
                                    AppColors.primaryColor,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: _buildStatCard(
                                    "Revenue",
                                    "\$${_totalRevenue.toStringAsFixed(2)}",
                                    Icons.attach_money,
                                    Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    "Customers",
                                    "$_totalCustomers",
                                    Icons.people_outline,
                                    Colors.blue,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: _buildStatCard(
                                    "Menu Items",
                                    "$_totalMenuItems",
                                    Icons.restaurant_menu,
                                    Colors.purple,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      /// REVIEWS
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: cardDecoration(),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: AppColors.primaryColor,
                              size: 32.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              _averageRating > 0
                                  ? _averageRating.toStringAsFixed(1)
                                  : "0.0",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 28.sp,
                                color: AppColors.textColor,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                "$_totalReviews Reviews",
                                style: TextStyle(
                                  color: AppColors.textLightColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      /// POPULAR ITEMS
                      Text(
                        "Popular Items",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      SizedBox(
                        height: 160.h,
                        child: _popularItems.isEmpty
                            ? Center(
                                child: Text(
                                  "No orders yet",
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              )
                            : ListView(
                                scrollDirection: Axis.horizontal,
                                children: _popularItems.map((item) {
                                  return _buildPopularItem(
                                    item['imageUrl'] ?? '',
                                    item['name'],
                                    item['count'],
                                  );
                                }).toList(),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildOrderCard(String number, String title, Color color) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 40.sp,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: const Color(0xff838799)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: AppColors.textLightColor),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularItem(String imageUrl, String name, int count) {
    return Container(
      width: 160.w,
      margin: EdgeInsets.only(right: 12.w),
      padding: EdgeInsets.all(12.w),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // ✅ يمنع overflow
        children: [
          Container(
            height: 90.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 90.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.fastfood,
                            size: 40.sp,
                            color: Colors.grey.shade500,
                          ),
                        );
                      },
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.fastfood,
                      size: 40.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
          ),
          SizedBox(height: 8.h),
          Flexible(
            // ✅ يمنع overflow للنص
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "$count orders",
            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
