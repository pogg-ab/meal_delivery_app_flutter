// lib/app.dart (Fully Corrected & Ready to Paste)

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meal_ordering_app/blocs/order/order_bloc.dart';
import 'package:meal_ordering_app/pages/auth/forgot_password_page.dart';
import 'package:meal_ordering_app/pages/auth/reset_password_page.dart';
import 'package:provider/provider.dart'; // ✅ Provider is correctly imported
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'blocs/cart/cart_bloc.dart';
import 'blocs/restaurant/restaurant_bloc.dart';
import 'core/theme.dart';
import 'models/menu_item.dart';
import 'models/restaurant.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/otp_verification_page.dart';
import 'pages/auth/account_page.dart';
import 'pages/auth/registration_page.dart';
import 'pages/delivery/looking_for_a_driver.dart';
import 'pages/delivery/order-tracking.dart';
import 'pages/delivery/select_location.dart';
import 'pages/dining_experience/cart_page.dart';
import 'pages/dining_experience/dining_experience_page.dart';
import 'pages/dining_experience/food_preparation.dart';
import 'pages/dining_experience/order_detail.dart';
import 'pages/dining_experience/order_status.dart';
import 'pages/dining_experience/orders_screen.dart';
import 'pages/home/home_page.dart';
import 'pages/home/notification_page.dart';
import 'pages/payment/payment.dart';
import 'pages/payment/payment_success.dart';
import 'pages/restaurants/restaurant_detail_page.dart';
import 'pages/restaurants/restaurant_list_page.dart';
import 'providers/user_provider.dart'; // ✅ Your UserProvider is correctly imported
import 'widgets/menu_item_detail_sheet.dart';

Future<bool> checkAuthStatus() async {
  final prefs = await SharedPreferences.getInstance();
  final accessToken = prefs.getString('accessToken');

  if (accessToken == null || accessToken.isEmpty) return false;

  final isExpired = JwtDecoder.isExpired(accessToken);
  if (isExpired) {
    // Clean up expired tokens
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    await prefs.remove('currentUser'); // Also remove the cached user data
    return false;
  }
  return true;
}

// Your router configuration remains the same. No changes needed here.
final GoRouter _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    const unauthenticatedRoutes = [
      '/login',
      '/register',
      '/otp-verification',
      '/forgot-password',
      '/reset-password',
    ];

    final location = state.uri.toString();
    final isGoingToUnauthenticated = unauthenticatedRoutes.contains(location);
    final isLoggedIn = await checkAuthStatus();

    if (!isLoggedIn && !isGoingToUnauthenticated) {
      return '/login';
    }

    if (isLoggedIn && isGoingToUnauthenticated) {
      return '/';
    }

    return null;
  },
  routes: <GoRoute>[
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegistrationPage(),
    ),
    GoRoute(
      path: '/otp-verification',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return OtpVerificationPage(email: email);
      },
    ),
    GoRoute(
      path: '/restaurants',
      builder: (context, state) => const RestaurantListPage(),
    ),
    GoRoute(path: '/cart', builder: (context, state) => CartPage()),
    GoRoute(path: '/account', builder: (context, state) => const AccountPage()),
    GoRoute(
      path: '/restaurantsdetail',
      builder: (context, state) {
        final restaurant = state.extra as Restaurant?;
        return restaurant != null
            ? RestaurantDetailPage(restaurant: restaurant)
            : const Scaffold(body: Center(child: Text('Restaurant not found')));
      },
    ),
    GoRoute(
      path: '/dining_experience',
      builder: (context, state) => const DiningExperiencePage(),
    ),
    GoRoute(
      path: '/food_preparation',
      builder: (context, state) => const FoodPreparationPage(),
    ),
    GoRoute(
      path: '/order_detail',
      builder: (context, state) => const OrderDetailScreen(),
    ),
    GoRoute(
      path: '/order_status',
      builder: (context, state) => const OrderStatusPage(),
    ),
    GoRoute(path: '/payment', builder: (context, state) => const PaymentPage()),
    GoRoute(
      path: '/payment_success',
      builder: (context, state) => const PaymentSuccessPage(),
    ),
    GoRoute(
      path: '/menu_item_detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final menuItem = extra['menuItem'] as MenuItem?;
        final restaurant = extra['restaurant'] as Restaurant?;
        return (menuItem != null && restaurant != null)
            ? MenuItemDetailSheet(menuItem: menuItem, restaurant: restaurant)
            : const Scaffold(body: Center(child: Text('Missing data')));
      },
    ),
    GoRoute(path: '/orders', builder: (context, state) => OrdersPage()),
    GoRoute(path: '/profile', builder: (context, state) => const AccountPage()),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => NotificationPage(),
    ),
    GoRoute(
      path: '/select_location',
      builder: (context, state) => const SelectLocationPage(),
    ),
    GoRoute(
      path: '/looking_for_a_driver',
      builder: (context, state) => const LookingForaDriver(),
    ),
    GoRoute(
      path: '/delivery_tracking',
      builder: (context, state) => const DeliveryTrackingPage(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return ResetPasswordPage(email: email);
      },
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ --- THIS IS THE CORRECTED STRUCTURE ---
    // Use MultiProvider to combine both BLoCs and ChangeNotifiers.
    return MultiProvider(
      providers: [
        // Your new ChangeNotifierProvider for the user state
        ChangeNotifierProvider(create: (_) => UserProvider()),

        // Your existing BlocProviders
        BlocProvider<RestaurantBloc>(create: (_) => RestaurantBloc()),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<OrderBloc>(create: (_) => OrderBloc()),
      ],
      // The rest of your app builds as a child of these providers
      child: MaterialApp.router(
        title: 'Food Delivery App',
        theme: appTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
    // ✅ --- END OF CORRECTION ---
  }
}
