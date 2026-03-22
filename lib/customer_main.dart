// main.dart
import 'package:cookin/core/themes/app_theme.dart';
import 'package:cookin/features/auth/cubit/auth_cubit.dart';
import 'package:cookin/features/auth/pages/login_page.dart';
import 'package:cookin/features/auth/services/auth_service.dart';
import 'package:cookin/features/customer/cart/cubit/cart_cubit.dart';
import 'package:cookin/features/customer/home/cubit/home_cubit.dart';
import 'package:cookin/features/customer/home/pages/bottom_navbar.dart';
import 'package:cookin/features/customer/home/pages/location_selection_page.dart';
import 'package:cookin/features/customer/order/cubit/order_cubit.dart';
import 'package:cookin/features/customer/restaurant/cubit/restaurant_details_cubit.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authService = AuthService();
  final bool isLoggedIn = await authService.isUserLoggedIn();

  final prefs = await SharedPreferences.getInstance();
  final bool locationSelected = prefs.getBool('location_selected') ?? false;

  final cartCubit = RestaurantDetailsCubit();

  runApp(
    CustomerApp(
      isLoggedIn: isLoggedIn,
      locationSelected: locationSelected,
      cartCubit: cartCubit,
    ),
  );
}

class CustomerApp extends StatelessWidget {
  final bool isLoggedIn;
  final bool locationSelected;
  final RestaurantDetailsCubit cartCubit;

  const CustomerApp({
    super.key,
    required this.isLoggedIn,
    required this.locationSelected,
    required this.cartCubit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(create: (_) => OrderCubit()),
        BlocProvider.value(value: cartCubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Cookin Customer',
            theme: AppTheme.lightTheme,
            home: _getInitialPage(),
          );
        },
      ),
    );
  }

  Widget _getInitialPage() {
    if (!isLoggedIn) {
      return const LoginPage(appRole: "customer");
    }

    if (!locationSelected) {
      return const LocationSelectionPage();
    }

    return const BottomNavbar();
  }
}

//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//
//   final authService = AuthService();
//   final bool isLoggedIn = await authService.isUserLoggedIn();
//
//   final prefs = await SharedPreferences.getInstance();
//   final bool locationSelected = prefs.getBool('location_selected') ?? false;
//
//   final cartCubit = RestaurantDetailsCubit();
//
//   runApp(
//     CustomerApp(
//       isLoggedIn: isLoggedIn,
//       locationSelected: locationSelected,
//       cartCubit: cartCubit,
//     ),
//   );
// }
//
// class CustomerApp extends StatelessWidget {
//   final bool isLoggedIn;
//   final RestaurantDetailsCubit cartCubit;
//
//   const CustomerApp({
//     super.key,
//     required this.isLoggedIn,
//     required this.cartCubit,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => AuthCubit()),
//         BlocProvider(create: (_) => HomeCubit()),
//         // ✅ توفير Cubit السلة لجميع الصفحات
//         BlocProvider.value(value: cartCubit),
//       ],
//       child: ScreenUtilInit(
//         designSize: const Size(375, 812),
//         minTextAdapt: true,
//         splitScreenMode: true,
//         builder: (context, child) {
//           return MaterialApp(
//             debugShowCheckedModeBanner: false,
//             title: 'Cookin Customer',
//             theme: AppTheme.lightTheme,
//             home: isLoggedIn
//                 ? const HomePage()
//                 : const LoginPage(appRole: "customer"),
//           );
//         },
//       ),
//     );
//   }
// }
