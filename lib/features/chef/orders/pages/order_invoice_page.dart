// import 'package:cookin/core/constants/app_colors.dart';
// import 'package:cookin/features/customer/order/models/order_model.dart';
// import 'package:cookin/features/customer/order/services/order_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class OrderInvoicePage extends StatefulWidget {
//   final String orderId;
//   final OrderModel? order;
//   final VoidCallback? onStatusChanged;
//
//   const OrderInvoicePage({
//     super.key,
//     required this.orderId,
//     this.order,
//     this.onStatusChanged,
//   });
//
//   @override
//   State<OrderInvoicePage> createState() => _OrderInvoicePageState();
// }
//
// class _OrderInvoicePageState extends State<OrderInvoicePage> {
//   late OrderModel _order;
//   bool _isLoading = true;
//   bool _isUpdating = false;
//   final OrderService _orderService = OrderService();
//
//   @override
//   void initState() {
//     super.initState();
//     if (widget.order != null) {
//       _order = widget.order!;
//       _isLoading = false;
//     } else {
//       _loadOrder();
//     }
//   }
//
//   Future<void> _loadOrder() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       // Get all orders and find the one with matching ID
//       // Note: You might want to create a getOrderById method in OrderService
//       final orders = await _orderService.getCustomerOrders('');
//       final order = orders.firstWhere(
//         (o) => o.id == widget.orderId,
//         orElse: () => throw Exception('Order not found'),
//       );
//
//       setState(() {
//         _order = order;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Error loading order: $e');
//     }
//   }
//
//   Future<void> _updateOrderStatus(String newStatus) async {
//     setState(() {
//       _isUpdating = true;
//     });
//
//     try {
//       await _orderService.updateOrderStatus(widget.orderId, newStatus);
//
//       setState(() {
//         _order = OrderModel(
//           id: _order.id,
//           userId: _order.userId,
//           restaurantId: _order.restaurantId,
//           restaurantName: _order.restaurantName,
//           customerName: _order.customerName,
//           customerPhone: _order.customerPhone,
//           address: _order.address,
//           items: _order.items,
//           subtotal: _order.subtotal,
//           deliveryFee: _order.deliveryFee,
//           serviceFee: _order.serviceFee,
//           total: _order.total,
//           paymentMethod: _order.paymentMethod,
//           orderStatus: newStatus,
//           createdAt: _order.createdAt,
//           deliveredAt: _order.deliveredAt,
//         );
//       });
//
//       if (widget.onStatusChanged != null) {
//         widget.onStatusChanged!();
//       }
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Order ${newStatus.toUpperCase()} successfully'),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error updating order: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         _isUpdating = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return Scaffold(
//         backgroundColor: Colors.white,
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Padding(
//         padding: EdgeInsets.all(24.w),
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.symmetric(vertical: 24.0.h),
//               child: Row(
//                 children: [
//                   InkWell(
//                     onTap: () => Navigator.pop(context),
//                     child: Container(
//                       width: 45.w,
//                       height: 45.w,
//                       decoration: const BoxDecoration(
//                         color: Color(0xffF6F6F6),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(
//                         Icons.arrow_back_ios_new_rounded,
//                         size: 20.sp,
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 20.w),
//                   Text(
//                     "Order #${_order.id.substring(_order.id.length - 8)}",
//                     style: TextStyle(
//                       fontSize: 18.sp,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             /// CUSTOMER INFO CARD
//             Container(
//               padding: EdgeInsets.all(16.w),
//               margin: EdgeInsets.only(bottom: 16.h),
//               decoration: BoxDecoration(
//                 color: const Color(0xffF6F6F6),
//                 borderRadius: BorderRadius.circular(16.r),
//                 border: Border.all(color: const Color(0xffE5E5E5), width: 2),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Customer Information",
//                     style: TextStyle(
//                       color: AppColors.textColor,
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(height: 12.h),
//                   Row(
//                     children: [
//                       Icon(
//                         Icons.person_outline,
//                         size: 18.sp,
//                         color: AppColors.primaryColor,
//                       ),
//                       SizedBox(width: 8.w),
//                       Text(
//                         _order.customerName,
//                         style: TextStyle(
//                           fontSize: 14.sp,
//                           color: AppColors.textColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 8.h),
//                   Row(
//                     children: [
//                       Icon(
//                         Icons.phone_outlined,
//                         size: 18.sp,
//                         color: AppColors.primaryColor,
//                       ),
//                       SizedBox(width: 8.w),
//                       Text(
//                         _order.customerPhone,
//                         style: TextStyle(
//                           fontSize: 14.sp,
//                           color: AppColors.textColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 8.h),
//                   Row(
//                     children: [
//                       Icon(
//                         Icons.location_on_outlined,
//                         size: 18.sp,
//                         color: AppColors.primaryColor,
//                       ),
//                       SizedBox(width: 8.w),
//                       Expanded(
//                         child: Text(
//                           _order.address,
//                           style: TextStyle(
//                             fontSize: 14.sp,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             /// ORDER ITEMS CARD
//             Expanded(
//               child: Container(
//                 padding: EdgeInsets.all(16.w),
//                 decoration: BoxDecoration(
//                   color: const Color(0xffF6F6F6),
//                   borderRadius: BorderRadius.circular(16.r),
//                   border: Border.all(color: const Color(0xffE5E5E5), width: 2),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       "Order Items",
//                       style: TextStyle(
//                         color: AppColors.textColor,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 14.h),
//                     Expanded(
//                       child: ListView.separated(
//                         itemCount: _order.items.length,
//                         separatorBuilder: (_, __) =>
//                             Divider(color: Colors.grey.shade300, height: 12.h),
//                         itemBuilder: (context, index) {
//                           final item = _order.items[index];
//                           return Padding(
//                             padding: EdgeInsets.symmetric(vertical: 4.h),
//                             child: Row(
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.circular(8.r),
//                                   child: Container(
//                                     width: 40.w,
//                                     height: 40.w,
//                                     color: Colors.white,
//                                     child: item.imageUrl.isNotEmpty
//                                         ? Image.network(
//                                             item.imageUrl,
//                                             width: 40.w,
//                                             height: 40.w,
//                                             fit: BoxFit.cover,
//                                             errorBuilder: (_, __, ___) => Icon(
//                                               Icons.fastfood,
//                                               size: 20.sp,
//                                               color: Colors.grey,
//                                             ),
//                                           )
//                                         : Icon(
//                                             Icons.fastfood,
//                                             size: 20.sp,
//                                             color: Colors.grey,
//                                           ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 12.w),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         item.name,
//                                         style: TextStyle(
//                                           fontSize: 14.sp,
//                                           fontWeight: FontWeight.w600,
//                                           color: AppColors.textColor,
//                                         ),
//                                       ),
//                                       Text(
//                                         "x${item.quantity}",
//                                         style: TextStyle(
//                                           fontSize: 12.sp,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Text(
//                                   "\$${item.total.toStringAsFixed(2)}",
//                                   style: TextStyle(
//                                     fontSize: 14.sp,
//                                     fontWeight: FontWeight.bold,
//                                     color: AppColors.primaryColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             SizedBox(height: 16.h),
//
//             /// TOTAL CARD
//             Container(
//               padding: EdgeInsets.all(16.w),
//               decoration: BoxDecoration(
//                 color: const Color(0xffF6F6F6),
//                 borderRadius: BorderRadius.circular(16.r),
//                 border: Border.all(color: const Color(0xffE5E5E5), width: 2),
//               ),
//               child: Column(
//                 children: [
//                   _buildTotalRow("Subtotal", _order.subtotal),
//                   _buildTotalRow("Delivery Fee", _order.deliveryFee),
//                   if (_order.serviceFee > 0)
//                     _buildTotalRow("Service Fee", _order.serviceFee),
//                   Divider(color: Colors.grey.shade300, height: 16.h),
//                   _buildTotalRow("TOTAL", _order.total, isTotal: true),
//                 ],
//               ),
//             ),
//
//             SizedBox(height: 16.h),
//
//             /// STATUS BUTTONS (تظهر فقط للطلبات pending و accepted)
//             if (_order.orderStatus == 'pending' ||
//                 _order.orderStatus == 'accepted')
//               _buildStatusButtons(),
//
//             SizedBox(height: 16.h),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTotalRow(String title, double amount, {bool isTotal = false}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               color: isTotal ? AppColors.textColor : Colors.grey.shade700,
//               fontSize: isTotal ? 16.sp : 14.sp,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//           Text(
//             "\$${amount.toStringAsFixed(2)}",
//             style: TextStyle(
//               color: isTotal ? AppColors.primaryColor : AppColors.textColor,
//               fontSize: isTotal ? 18.sp : 14.sp,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatusButtons() {
//     if (_order.orderStatus == 'pending') {
//       return Row(
//         children: [
//           /// REJECT BUTTON
//           Expanded(
//             child: InkWell(
//               onTap: _isUpdating ? null : () => _updateOrderStatus('rejected'),
//               child: Container(
//                 padding: EdgeInsets.all(14.w),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12.r),
//                   border: Border.all(
//                     color: Colors.red.withOpacity(0.5),
//                     width: 1.5,
//                   ),
//                 ),
//                 child: Center(
//                   child: _isUpdating
//                       ? SizedBox(
//                           width: 20.sp,
//                           height: 20.sp,
//                           child: const CircularProgressIndicator(
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : const Text(
//                           "REJECT",
//                           style: TextStyle(
//                             color: Colors.red,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ),
//
//           SizedBox(width: 12.w),
//
//           /// ACCEPT BUTTON
//           Expanded(
//             child: InkWell(
//               onTap: _isUpdating ? null : () => _updateOrderStatus('accepted'),
//               child: Container(
//                 padding: EdgeInsets.all(14.w),
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryColor,
//                   borderRadius: BorderRadius.circular(12.r),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primaryColor.withOpacity(0.2),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Center(
//                   child: _isUpdating
//                       ? SizedBox(
//                           width: 20.sp,
//                           height: 20.sp,
//                           child: const CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : const Text(
//                           "ACCEPT",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       );
//     } else if (_order.orderStatus == 'accepted') {
//       return Row(
//         children: [
//           /// COMPLETE BUTTON
//           Expanded(
//             child: InkWell(
//               onTap: _isUpdating ? null : () => _updateOrderStatus('completed'),
//               child: Container(
//                 padding: EdgeInsets.all(14.w),
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryColor,
//                   borderRadius: BorderRadius.circular(12.r),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primaryColor.withOpacity(0.2),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Center(
//                   child: _isUpdating
//                       ? SizedBox(
//                           width: 20.sp,
//                           height: 20.sp,
//                           child: const CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : const Text(
//                           "MARK AS COMPLETED",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
// }
// features/chef/orders/pages/order_invoice_page.dart
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/customer/order/models/order_model.dart';
import 'package:cookin/features/customer/order/services/order_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class OrderInvoicePage extends StatefulWidget {
  final String orderId;
  final OrderModel? order;
  final VoidCallback? onStatusChanged;

  const OrderInvoicePage({
    super.key,
    required this.orderId,
    this.order,
    this.onStatusChanged,
  });

  @override
  State<OrderInvoicePage> createState() => _OrderInvoicePageState();
}

class _OrderInvoicePageState extends State<OrderInvoicePage> {
  late OrderModel _order;
  bool _isLoading = true;
  bool _isUpdating = false;
  final OrderService _orderService = OrderService();

  @override
  void initState() {
    super.initState();
    if (widget.order != null) {
      _order = widget.order!;
      _isLoading = false;
    } else {
      _loadOrder();
    }
  }

  Future<void> _loadOrder() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final orders = await _orderService.getCustomerOrders('');
      final order = orders.firstWhere(
        (o) => o.id == widget.orderId,
        orElse: () => throw Exception('Order not found'),
      );

      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error loading order: $e');
    }
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      await _orderService.updateOrderStatus(widget.orderId, newStatus);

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
          orderStatus: newStatus,
          createdAt: _order.createdAt,
          deliveredAt: _order.deliveredAt,
        );
      });

      if (widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order ${newStatus.toUpperCase()} successfully'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating order: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    } finally {
      setState(() {
        _isUpdating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final dateFormat = DateFormat('MMMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER (غير قابل للتمرير)
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 45.w,
                      height: 45.w,
                      decoration: const BoxDecoration(
                        color: Color(0xffF6F6F6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20.sp,
                        color: AppColors.textColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 20.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Order #${_order.id.substring(_order.id.length - 8)}",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          _order.orderStatus.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// CONTENT (قابل للتمرير)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    /// CUSTOMER INFO CARD
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: const Color(0xffF6F6F6),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xffE5E5E5),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.person,
                                size: 20.sp,
                                color: AppColors.primaryColor,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Customer Information",
                                style: TextStyle(
                                  color: AppColors.textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          _buildInfoRow(
                            Icons.person_outline,
                            "Name",
                            _order.customerName,
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow(
                            Icons.phone_outlined,
                            "Phone",
                            _order.customerPhone,
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow(
                            Icons.location_on_outlined,
                            "Address",
                            _order.address,
                            multiline: true,
                          ),
                        ],
                      ),
                    ),

                    /// ORDER INFO CARD
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: const Color(0xffF6F6F6),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xffE5E5E5),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 20.sp,
                                color: AppColors.primaryColor,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Order Information",
                                style: TextStyle(
                                  color: AppColors.textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          _buildInfoRow(
                            Icons.calendar_today,
                            "Date",
                            dateFormat.format(_order.createdAt),
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow(
                            Icons.access_time,
                            "Time",
                            timeFormat.format(_order.createdAt),
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow(
                            Icons.payment,
                            "Payment Method",
                            _order.paymentMethod,
                          ),
                          if (_order.deliveredAt != null) ...[
                            SizedBox(height: 12.h),
                            _buildInfoRow(
                              Icons.delivery_dining,
                              "Delivered At",
                              "${dateFormat.format(_order.deliveredAt!)} at ${timeFormat.format(_order.deliveredAt!)}",
                            ),
                          ],
                        ],
                      ),
                    ),

                    /// ORDER ITEMS CARD
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: const Color(0xffF6F6F6),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xffE5E5E5),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.shopping_bag_outlined,
                                size: 20.sp,
                                color: AppColors.primaryColor,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Order Items (${_order.items.length})",
                                style: TextStyle(
                                  color: AppColors.textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          ..._order.items.map((item) => _buildItemRow(item)),
                        ],
                      ),
                    ),

                    /// TOTAL CARD
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: const Color(0xffF6F6F6),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xffE5E5E5),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildTotalRow("Subtotal", _order.subtotal),
                          _buildTotalRow("Delivery Fee", _order.deliveryFee),
                          if (_order.serviceFee > 0)
                            _buildTotalRow("Service Fee", _order.serviceFee),
                          Divider(color: Colors.grey.shade300, height: 16.h),
                          _buildTotalRow("TOTAL", _order.total, isTotal: true),
                        ],
                      ),
                    ),

                    /// STATUS BUTTONS
                    if (_order.orderStatus == 'pending' ||
                        _order.orderStatus == 'accepted')
                      Padding(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: _buildStatusButtons(),
                      ),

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
          width: 85.w,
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

  Widget _buildItemRow(OrderItemModel item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              width: 45.w,
              height: 45.w,
              color: Colors.white,
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      width: 45.w,
                      height: 45.w,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.fastfood, size: 20.sp, color: Colors.grey),
                    )
                  : Icon(Icons.fastfood, size: 20.sp, color: Colors.grey),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                Text(
                  "Quantity: ${item.quantity}",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  "\$${item.price.toStringAsFixed(2)} each",
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "\$${item.total.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String title, double amount, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isTotal ? AppColors.textColor : Colors.grey.shade700,
              fontSize: isTotal ? 16.sp : 14.sp,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: isTotal ? AppColors.primaryColor : AppColors.textColor,
              fontSize: isTotal ? 18.sp : 14.sp,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButtons() {
    if (_order.orderStatus == 'pending') {
      return Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: _isUpdating ? null : () => _updateOrderStatus('rejected'),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: _isUpdating
                      ? SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "REJECT",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: InkWell(
              onTap: _isUpdating ? null : () => _updateOrderStatus('accepted'),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: _isUpdating
                      ? SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "ACCEPT",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      );
    } else if (_order.orderStatus == 'accepted') {
      return Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: _isUpdating ? null : () => _updateOrderStatus('completed'),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: _isUpdating
                      ? SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "MARK AS COMPLETED",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Color _getStatusColor() {
    switch (_order.orderStatus) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}
