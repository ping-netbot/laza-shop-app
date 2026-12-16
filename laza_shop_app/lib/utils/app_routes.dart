import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../screens/cart_screen.dart';
import '../screens/home_screen.dart';
import '../screens/product_details_screen.dart';
import '../screens/sign_up_screen.dart';

/// Named routes for the app.
class AppRoutes {
  const AppRoutes._();

  static const String signUp = '/';
  static const String home = '/home';
  static const String productDetails = '/product-details';
  static const String cart = '/cart';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.signUp:
        return _fade(const SignUpScreen(), settings);
      case AppRoutes.home:
        return _fade(const HomeScreen(), settings);
      case AppRoutes.cart:
        return _slide(const CartScreen(), settings);
      case AppRoutes.productDetails:
        final Object? arguments = settings.arguments;
        if (arguments is ProductModel) {
          return _slide(ProductDetailsScreen(product: arguments), settings);
        }
        return _fade(const HomeScreen(), settings);
      default:
        return _fade(const SignUpScreen(), settings);
    }
  }

  /// The sign-up flow uses a fade transition, as the brief asks.
  static PageRouteBuilder<dynamic> _fade(Widget child, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) => child,
      transitionsBuilder: _fadeBuilder,
    );
  }

  static Widget _fadeBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget page,
  ) {
    return FadeTransition(opacity: animation, child: page);
  }

  /// Product navigation slides in from the side.
  static PageRouteBuilder<dynamic> _slide(
    Widget child,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) => child,
      transitionsBuilder: _slideBuilder,
    );
  }

  static Widget _slideBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget page,
  ) {
    final Animation<Offset> offset = Tween<Offset>(
      begin: const Offset(0.12, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
    return SlideTransition(
      position: offset,
      child: FadeTransition(opacity: animation, child: page),
    );
  }
}
