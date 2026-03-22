// features/customer/order/pages/checkout_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/widgets/auth_button.dart';
import 'package:cookin/features/customer/cart/models/cart_item_model.dart';
import 'package:cookin/features/customer/order/cubit/order_cubit.dart';
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/pages/order_success_page.dart';
import 'package:cookin/features/customer/order/widgets/payment_method_tile.dart';
import 'package:cookin/features/customer/order/widgets/price_row.dart';
import 'package:cookin/features/customer/restaurant/cubit/restaurant_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutPage extends StatefulWidget {
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String address;

  const CheckoutPage({
    super.key,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.address,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _selectedPayment = 0;
  bool _isLoading = false;
  String _userId = '';
  String _userName = '';
  final TextEditingController _phoneController = TextEditingController();

  final List<PaymentMethod> _paymentMethods = const [
    PaymentMethod(
      id: 0,
      title: "Cash on Delivery",
      icon: Icons.payments_outlined,
    ),
    PaymentMethod(id: 1, title: "Credit Card", icon: Icons.credit_card),
    PaymentMethod(id: 2, title: "PayPal", icon: Icons.payment),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('uid') ?? '';
    setState(() => _userId = userId);

    if (userId.isNotEmpty) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        if (userDoc.exists) {
          setState(() => _userName = userDoc.data()?['name'] ?? 'User');
        }
      } catch (e) {
        print('Error fetching user name: $e');
      }

      final savedPhone = prefs.getString('userPhone');
      if (savedPhone != null && savedPhone.isNotEmpty) {
        _phoneController.text = savedPhone;
      }
    }
  }

  Future<void> _savePhoneToPrefs(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userPhone', phone);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.subtotal + widget.deliveryFee;
    final cubit = context.read<RestaurantDetailsCubit>();
    final cartItems = cubit.cartItems;
    final restaurantId = cubit.currentRestaurantId ?? '';
    final restaurantName = cubit.products.isNotEmpty
        ? (cubit.products.first.restaurantName ?? 'Restaurant')
        : 'Restaurant';

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCustomerInfo(),
                    SizedBox(height: 30.h),
                    _buildPaymentMethods(),
                    SizedBox(height: 30.h),
                    _buildOrderSummary(cartItems.length, total),
                  ],
                ),
              ),
            ),
            _buildConfirmButton(
              context,
              total,
              cubit,
              restaurantId,
              restaurantName,
              cartItems,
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
            borderRadius: BorderRadius.circular(50.r),
            child: Container(
              width: 45.w,
              height: 45.w,
              decoration: const BoxDecoration(
                color: Color(0xffECF0F4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20.sp,
                color: AppColors.textColor,
              ),
            ),
          ),
          SizedBox(width: 18.w),
          Text(
            "Checkout",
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

  Widget _buildCustomerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "CUSTOMER INFORMATION",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 12.h),

        /// Name Field
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xffF6F6F6),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(
                Icons.person_outline,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Text(
                _userName.isNotEmpty ? _userName : "Loading...",
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        /// Phone Field
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xffF6F6F6),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: "Phone Number",
              prefixIcon: Icon(
                Icons.phone_outlined,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
          ),
        ),

        SizedBox(height: 24.h),

        /// Delivery Address
        Text(
          "DELIVERY ADDRESS",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 12.h),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xffF6F6F6),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryColor,
                size: 22.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  widget.address,
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "PAYMENT METHOD",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 12.h),
        ..._paymentMethods.map(
          (method) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: PaymentMethodTile(
              id: method.id,
              title: method.title,
              icon: method.icon,
              selectedId: _selectedPayment,
              onTap: (id) => setState(() => _selectedPayment = id),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(int itemCount, double total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ORDER SUMMARY",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 15.h),
        PriceRow(title: "Subtotal ($itemCount items)", price: widget.subtotal),
        PriceRow(title: "Delivery Fee", price: widget.deliveryFee),
        Divider(color: Colors.grey.shade300, thickness: 1.h, height: 24.h),
        PriceRow(title: "Total", price: total, isTotal: true),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _buildConfirmButton(
    BuildContext context,
    double total,
    RestaurantDetailsCubit cubit,
    String restaurantId,
    String restaurantName,
    List<CartItemModel> cartItems,
  ) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : AuthButton(
              text: "CONFIRM ORDER",
              onPressed: () => _confirmOrder(
                context,
                total,
                cubit,
                restaurantId,
                restaurantName,
                cartItems,
              ),
            ),
    );
  }

  Future<void> _confirmOrder(
    BuildContext context,
    double total,
    RestaurantDetailsCubit cubit,
    String restaurantId,
    String restaurantName,
    List<CartItemModel> cartItems,
  ) async {
    final userPhone = _phoneController.text.trim();
    if (userPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    if (_userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found. Please login again.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _savePhoneToPrefs(userPhone);

      final orderItems = cartItems.map((item) {
        return OrderItemModel(
          productId: item.productId,
          name: item.name,
          categoryId: item.categoryId,
          quantity: item.quantity,
          price: item.price,
          imageUrl: item.imageUrl,
          description: item.description,
        );
      }).toList();

      final order = OrderModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _userId,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        customerName: _userName,
        customerPhone: userPhone,
        address: widget.address,
        items: orderItems,
        subtotal: widget.subtotal,
        deliveryFee: widget.deliveryFee,
        serviceFee: 0,
        total: total,
        paymentMethod: _paymentMethods[_selectedPayment].title,
        orderStatus: 'pending',
        createdAt: DateTime.now(),
      );

      await context.read<OrderCubit>().createOrder(order);
      cubit.clearCart();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error placing order: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class PaymentMethod {
  final int id;
  final String title;
  final IconData icon;

  const PaymentMethod({
    required this.id,
    required this.title,
    required this.icon,
  });
}
