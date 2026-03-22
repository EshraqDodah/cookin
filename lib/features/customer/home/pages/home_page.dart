// features/customer/home/pages/home_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/pages/login_page.dart';
import 'package:cookin/features/customer/home/cubit/home_cubit.dart';
import 'package:cookin/features/customer/home/cubit/home_state.dart';
import 'package:cookin/features/customer/home/widgets/categories_list.dart';
import 'package:cookin/features/customer/home/widgets/greeting_text.dart';
import 'package:cookin/features/customer/home/widgets/home_header.dart';
import 'package:cookin/features/customer/home/widgets/restaurant_list.dart';
import 'package:cookin/features/customer/home/widgets/search_bar_widget.dart';
import 'package:cookin/features/customer/restaurant/pages/all_restaurants_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _userName = "Loading...";
  String _userLocation = "Loading...";
  String _greeting = "Hello";
  bool _isLoadingLocation = true;
  int _selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeCubit>().loadHomeData();
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await FirebaseAuth.instance.signOut();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage(appRole: 'customer')),
      );
    }
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('uid');

      String? userName;
      if (uid != null && uid.isNotEmpty) {
        final userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          userName = userDoc.get('name') ?? userDoc.get('displayName');
        }
      }

      userName ??= uid != null && uid.isNotEmpty
          ? "User ${uid.substring(0, 6)}"
          : "User";

      final savedLocation =
          prefs.getString('user_address') ?? "Location not set";
      final greeting = _getGreeting();

      if (mounted) {
        setState(() {
          _userName = userName!;
          _userLocation = savedLocation;
          _greeting = greeting;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      print("Error loading user data: $e");
      if (mounted) {
        setState(() {
          _userName = "User";
          _userLocation = "Location not set";
          _greeting = _getGreeting();
          _isLoadingLocation = false;
        });
      }
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HomeError) {
            return Center(child: Text(state.message));
          }

          if (state is HomeLoaded) {
            final categoriesList = state.categoriesMap.entries.toList();

            return SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeHeader(
                        location: _userLocation,
                        isLoading: _isLoadingLocation,
                        onTap: _logout,
                      ),
                      SizedBox(height: 24.h),
                      GreetingText(greeting: _greeting, userName: _userName),
                      SizedBox(height: 16.h),
                      CustomSearchBar(controller: _searchController),
                      SizedBox(height: 32.h),
                      _buildSectionHeader("All Categories"),
                      SizedBox(height: 20.h),
                      CategoriesList(
                        categories: categoriesList,
                        selectedIndex: _selectedCategory,
                        onCategorySelected: (index) {
                          setState(() {
                            _selectedCategory = index;
                          });
                        },
                      ),
                      SizedBox(height: 32.h),
                      _buildSectionHeader("Our Restaurants"),
                      SizedBox(height: 20.h),
                      RestaurantList(
                        restaurants: state.restaurants,
                        products: state.products,
                        categoriesMap: state.categoriesMap,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(color: AppColors.textColor, fontSize: 20.sp),
        ),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AllRestaurantsPage()),
            );
          },
          child: Row(
            children: [
              Text(
                "See All",
                style: TextStyle(color: AppColors.textColor, fontSize: 16.sp),
              ),
              SizedBox(width: 10.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: const Color(0xffA0A5BA),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
