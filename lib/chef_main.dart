import 'package:cookin/core/themes/app_theme.dart';
import 'package:cookin/features/auth/cubit/auth_cubit.dart';
import 'package:cookin/features/auth/pages/login_page.dart';
import 'package:cookin/features/auth/services/auth_service.dart';
import 'package:cookin/features/chef/home/pages/home_page.dart';
import 'package:cookin/features/chef/products/cubit/product_cubit.dart';
import 'package:cookin/features/chef/restaurant/cubit/restaurant_cubit.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authService = AuthService();
  final bool isLoggedIn = await authService.isUserLoggedIn();
  runApp(ChefApp(isLoggedIn: isLoggedIn));
}

class ChefApp extends StatelessWidget {
  final bool isLoggedIn;

  const ChefApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => RestaurantCubit()),
        BlocProvider(create: (_) => ProductCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Cookin Chef',
            theme: AppTheme.lightTheme,
            home: isLoggedIn
                ? const HomePage()
                : const LoginPage(appRole: 'chef'),
          );
        },
      ),
    );
  }
}
