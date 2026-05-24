import 'package:flutter/material.dart';
import 'package:localbite/features/auth/presentation/screens/splash_screen.dart';
import 'package:localbite/features/auth/presentation/screens/login_screen.dart';
import 'package:localbite/features/auth/presentation/screens/register_screen.dart';
import 'package:localbite/features/home/presentation/screens/home_screen.dart';
import 'package:localbite/features/restaurant/presentation/screens/restaurant_detail_screen.dart';
import 'package:localbite/features/cart/presentation/screens/cart_screen.dart';
import 'package:localbite/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:localbite/features/order/presentation/screens/order_tracking_screen.dart';
import 'package:localbite/features/auth/presentation/screens/profile_screen.dart';

class AppRouter {
  static const String initial = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String restaurantDetails = '/restaurant-details';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case restaurantDetails:
        final restaurantId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurantId: restaurantId),
        );
      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());
      case orders:
        return MaterialPageRoute(builder: (_) => const OrderTrackingScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
