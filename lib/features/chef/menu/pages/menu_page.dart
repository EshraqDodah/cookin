import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/products/pages/edit_product_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String? restaurantId;
  List<String> categories = ["All"];
  Map<String, String> categoryNamesMap = {};

  @override
  void initState() {
    super.initState();
    initRestaurant();
  }

  Future<void> initRestaurant() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    final restaurantSnapshot = await FirebaseFirestore.instance
        .collection('restaurants')
        .where('ownerId', isEqualTo: currentUser!.uid)
        .limit(1)
        .get();

    if (restaurantSnapshot.docs.isEmpty) return;

    setState(() {
      restaurantId = restaurantSnapshot.docs.first.id;
    });
  }

  Stream<QuerySnapshot> productsStream() {
    return FirebaseFirestore.instance
        .collection('products')
        .where('restaurantId', isEqualTo: restaurantId)
        .snapshots();
  }

  Stream<QuerySnapshot> categoriesStream() {
    return FirebaseFirestore.instance.collection('categories').snapshots();
  }

  List<Map<String, dynamic>> filterProducts(
    List<Map<String, dynamic>> products,
    String category,
  ) {
    if (category == "All") return products;

    final id = categoryNamesMap.entries
        .firstWhere((e) => e.value == category, orElse: () => MapEntry("", ""))
        .key;

    return products.where((p) => p["categoryId"] == id).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (restaurantId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: categoriesStream(),
      builder: (context, catSnapshot) {
        if (!catSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final cats = catSnapshot.data!.docs;

        categoryNamesMap = {};
        for (var doc in cats) {
          categoryNamesMap[doc.id] = doc['name'];
        }

        categories = ["All", ...categoryNamesMap.values];

        return DefaultTabController(
          length: categories.length,
          child: Scaffold(
            backgroundColor: AppColors.whiteColor,
            body: SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: productsStream(),
                builder: (context, productSnapshot) {
                  if (!productSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final products = productSnapshot.data!.docs.map((doc) {
                    return {
                      "id": doc.id,
                      ...doc.data() as Map<String, dynamic>,
                    };
                  }).toList();

                  final usedCategoryIds = <String>{};

                  for (var p in products) {
                    if (p["categoryId"] != null) {
                      usedCategoryIds.add(p["categoryId"]);
                    }
                  }

                  Map<String, String> categoryMap = {};

                  for (var id in usedCategoryIds) {
                    final snap = catSnapshot.data!.docs
                        .where((c) => c.id == id)
                        .toList();

                    if (snap.isNotEmpty) {
                      categoryMap[id] = snap.first['name'];
                    }
                  }

                  final categories = ["All", ...categoryMap.values];

                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Text(
                          'My Food List',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textColor,
                          ),
                        ),
                      ),

                      /// TABS
                      TabBar(
                        isScrollable: true,
                        labelColor: AppColors.primaryColor,
                        unselectedLabelColor: AppColors.textColor,
                        indicatorColor: AppColors.primaryColor,
                        tabs: categories.map((cat) => Tab(text: cat)).toList(),
                      ),

                      SizedBox(height: 20.h),

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Total ${products.length} items",
                            style: TextStyle(
                              color: AppColors.textLightColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),

                      Expanded(
                        child: TabBarView(
                          children: categories.map((cat) {
                            final filtered = filterProducts(products, cat);

                            return ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final product = filtered[index];

                                return FoodCard(
                                  product: product,
                                  categoryName:
                                      categoryNamesMap[product["categoryId"]] ??
                                      "",

                                  onEdit: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EditProductPage(
                                          product: Product.fromMap(
                                            product,
                                            product['id'],
                                          ),
                                        ),
                                      ),
                                    );
                                  },

                                  onDelete: () async {
                                    final confirm = await showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text("Delete Item"),
                                        content: const Text(
                                          "Are you sure you want to delete this item?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text(
                                              "Delete",
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await FirebaseFirestore.instance
                                          .collection('products')
                                          .doc(product['id'])
                                          .delete();
                                    }
                                  },
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class FoodCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final String categoryName; // اسم الفئة
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FoodCard({
    super.key,
    required this.product,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(12.w),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// IMAGE
          Container(
            height: 110.r,
            width: 110.r,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              color: const Color(0xff8e9baa),
              image: product['imageUrl'] != null
                  ? DecorationImage(
                      image: NetworkImage(product['imageUrl']),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),

          SizedBox(width: 14.w),

          /// DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// NAME + MENU
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product['name'] ?? "",
                        style: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_horiz,
                        size: 20.sp,
                        color: AppColors.textColor,
                      ),
                      color: const Color(0xffECF0F4),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      onSelected: (value) {
                        if (value == "edit") {
                          onEdit();
                        } else if (value == "delete") {
                          onDelete();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: "edit",
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit,
                                color: AppColors.primaryColor,
                                size: 18,
                              ),
                              SizedBox(width: 8.w),
                              const Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: "delete",
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 18,
                              ),
                              SizedBox(width: 8.w),
                              const Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                /// CATEGORY + PRICE
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        categoryName, // عرض اسم الفئة
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    Text(
                      '\$${product['price'] ?? 0}',
                      style: TextStyle(
                        color: AppColors.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
