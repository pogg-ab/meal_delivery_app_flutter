import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meal_ordering_app/blocs/notification/notification_bloc.dart';
import 'package:meal_ordering_app/blocs/notification/notification_event.dart';
import 'package:meal_ordering_app/blocs/order/order_bloc.dart';
import 'package:meal_ordering_app/models/notification_model.dart';
import 'package:meal_ordering_app/models/order_model.dart';
import 'package:meal_ordering_app/pages/auth/forgot_password_page.dart';
import 'package:meal_ordering_app/pages/auth/reset_password_page.dart';
import 'package:provider/provider.dart';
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
import 'providers/user_provider.dart';
import 'services/notification_service.dart';
import 'widgets/menu_item_detail_sheet.dart';

Future<bool> checkAuthStatus() async {
  final prefs = await SharedPreferences.getInstance();
  final accessToken = prefs.getString('accessToken');

  if (accessToken == null || accessToken.isEmpty) return false;

  final isExpired = JwtDecoder.isExpired(accessToken);
  if (isExpired) {
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    await prefs.remove('currentUser');
    return false;
  }
  return true;
}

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
      builder: (BuildContext context, GoRouterState state) {
        final order = state.extra as OrderModel;
        return OrderDetailScreen(order: order);
      },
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
    GoRoute(path: '/orders', builder: (context, state) => const OrdersPage()),
    GoRoute(path: '/profile', builder: (context, state) => const AccountPage()),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationPage(),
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

// --- MODIFIED: Converted to a StatefulWidget ---
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // --- NEW: Logic moved here from HomePage ---
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  void _initializeNotifications() {
    // We use the GoRouter's navigatorKey to get a context that is "above" all other scaffolds.
    final navigatorKey = _router.routerDelegate.navigatorKey;

    _notificationService.initialize((RemoteMessage message) {
      final notification = message.notification;
      // We need to ensure the context is available before showing the SnackBar
      if (notification != null && navigatorKey.currentContext != null) {
        // Create the model and add it to the BLoC
        final newNotification = NotificationModel(
          id: message.messageId ?? DateTime.now().toIso8601String(),
          title: notification.title ?? 'No Title',
          body: notification.body ?? 'No Body',
          receivedAt: DateTime.now(),
        );
        // Use the context from the navigatorKey to access the BLoC
        navigatorKey.currentContext!.read<NotificationBloc>().add(AddNotification(newNotification));

        // Use the same context to show a truly global SnackBar
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.white),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        notification.title ?? 'New Notification',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      if (notification.body != null)
                        Text(
                          notification.body!,
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: Theme.of(navigatorKey.currentContext!).colorScheme.secondary,
            behavior: SnackBarBehavior.floating,
            dismissDirection: DismissDirection.up,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(navigatorKey.currentContext!).size.height - 150,
              left: 12,
              right: 12,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            action: SnackBarAction(
              label: 'VIEW',
              textColor: Colors.white,
              onPressed: () => _router.go('/notifications'),
            ),
          ),
        );
      }
    });
  }
  // --- END OF NEW LOGIC ---

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
          lazy: false,
        ),
        BlocProvider<RestaurantBloc>(create: (_) => RestaurantBloc()),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<OrderBloc>(create: (_) => OrderBloc()),
        BlocProvider<NotificationBloc>(create: (_) => NotificationBloc()),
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