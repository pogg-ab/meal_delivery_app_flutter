import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meal_ordering_app/blocs/cart/cart_bloc.dart';
import 'package:meal_ordering_app/models/menu_item.dart';
import 'package:meal_ordering_app/models/restaurant.dart';
import 'package:meal_ordering_app/pages/auth/login_page.dart';
import 'package:meal_ordering_app/pages/auth/otp_verification_page.dart';
import 'package:meal_ordering_app/pages/auth/registration_page.dart';
import 'package:meal_ordering_app/pages/dining_experience/dining_experience_page.dart';
import 'package:meal_ordering_app/pages/dining_experience/food_preparation.dart';
import 'package:meal_ordering_app/pages/dining_experience/order_status.dart';
import 'package:meal_ordering_app/pages/dining_experience/orders_screen.dart';
import 'package:meal_ordering_app/pages/payment/payment.dart';
import 'package:meal_ordering_app/pages/payment/payment_success.dart';
import 'package:meal_ordering_app/pages/restaurants/restaurant_detail_page.dart';
import 'package:meal_ordering_app/widgets/menu_item_detail_sheet.dart';

import 'blocs/restaurant/restaurant_bloc.dart'; // Import your RestaurantBloc
import 'core/theme.dart';
import 'pages/home/home_page.dart';
import 'pages/restaurants/restaurant_list_page.dart'; // We will create this next

// Define your router configuration
final GoRouter _router = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    // Front-end only navigation: no login check yet
    return null; // Always allow navigation
  },

  routes: <GoRoute>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomePage();
      },
    ),
    // New route for the restaurant list page
    GoRoute(
      path: '/restaurants',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const RestaurantListPage();
      },
    ),
    GoRoute(
      path:
          '/restaurantsdetail', // Use a specific path that matches your navigation call
      builder: (BuildContext context, GoRouterState state) {
        // Try to get the restaurant object from 'extra' first
        final passedRestaurant = state.extra as Restaurant?;

        if (passedRestaurant != null) {
          return RestaurantDetailPage(restaurant: passedRestaurant);
        } else {
          // If not passed via 'extra', try to get it from path parameters (if you set it up)
          // Or, if you only navigate from HomePage with 'extra', you might not need a fallback for ID.
          // For now, if 'extra' is null, we'll show an error or navigate back.
          // A better approach if navigating by ID is to have: path: '/restaurants/:id'
          // and then fetch the restaurant by that ID.

          // Since we are passing the object directly via extra, if it's null, it's an error.
          return Scaffold(
            appBar: AppBar(title: Text('Error')),
            body: Center(child: Text('Restaurant details not found')),
          );
        }
      },
    ),

    GoRoute(
      path: '/dining_experience',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const DiningExperiencePage();
      },
    ),
    GoRoute(
      path: '/food_preparation',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const FoodPreparationPage();
      },
    ),
    GoRoute(
      path: '/order_status',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const OrderStatusPage();
      },
    ),
    GoRoute(
      path: '/payment',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const PaymentPage();
      },
    ),
    GoRoute(
      path: '/payment_success',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return const PaymentSuccessPage();
      },
    ),
    GoRoute(
      path: '/menu_item_detail',
      builder: (BuildContext context, GoRouterState state) {
        final extra = state.extra as Map<String, dynamic>?;

        if (extra == null ||
            extra['menuItem'] == null ||
            extra['restaurant'] == null) {
          // Defensive check to avoid null crash
          return const Scaffold(
            body: Center(child: Text('Missing data for menu item detail')),
          );
        }

        final menuItem = extra['menuItem'] as MenuItem;
        final restaurant = extra['restaurant'] as Restaurant;

        return MenuItemDetailSheet(menuItem: menuItem, restaurant: restaurant);
      },
    ),

    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegistrationPage(),
    ),
    GoRoute(
      path: '/otp-verification',
      builder: (context, state) {
        final phone = state.extra as String;
        return OtpVerificationPage(phone: phone);
      },
    ),
    GoRoute(
      path: '/orders',
      builder: (BuildContext context, GoRouterState state) {
        // If you pass filters here, you'd extract them from state.extra or parameters
        return OrdersPage();
      },
    ),

    //FoodPreparationPage
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RestaurantBloc>(
          create: (BuildContext context) => RestaurantBloc(),
        ),
        BlocProvider<CartBloc>(
          create: (BuildContext context) => CartBloc(), // Provide CartBloc here
        ),
      ],
      child: MaterialApp.router(
        title: 'Food Delivery App',
        theme: appTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
