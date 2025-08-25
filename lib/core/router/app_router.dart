import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/customer/screens/main_screen.dart';
import '../../features/customer/screens/store_detail_screen.dart';
import '../../features/customer/screens/cart_screen.dart';
import '../../features/customer/screens/checkout_screen.dart';
import '../../features/customer/screens/order_tracking_screen.dart';
import '../../features/customer/screens/profile_screen.dart';
import '../../features/courier/screens/courier_main_screen.dart';
import '../../features/courier/screens/order_detail_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isAuthenticated = authProvider.isAuthenticated;
      final user = authProvider.user;

      final location = state.uri.toString();
      
      // Handle splash screen
      if (location == '/splash') {
        return null;
      }

      // Handle onboarding
      if (location == '/onboarding') {
        return null;
      }

      // Redirect to login if not authenticated
      if (!isAuthenticated) {
        if (location.startsWith('/auth/')) {
          return null;
        }
        return '/auth/login';
      }

      // Redirect based on user role
      if (user != null) {
        if (user.role.toString().contains('courier')) {
          if (!location.startsWith('/courier')) {
            return '/courier';
          }
        } else {
          if (location.startsWith('/courier')) {
            return '/';
          }
        }
      }

      return null;
    },
    routes: [
      // Splash & Onboarding
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Customer Routes
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'store/:storeId',
            builder: (context, state) => StoreDetailScreen(
              storeId: state.pathParameters['storeId']!,
            ),
          ),
          GoRoute(
            path: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: 'checkout',
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: 'order/:orderId',
            builder: (context, state) => OrderTrackingScreen(
              orderId: state.pathParameters['orderId']!,
            ),
          ),
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // Courier Routes
      GoRoute(
        path: '/courier',
        builder: (context, state) => const CourierMainScreen(),
        routes: [
          GoRoute(
            path: 'order/:orderId',
            builder: (context, state) => OrderDetailScreen(
              orderId: state.pathParameters['orderId']!,
            ),
          ),
        ],
      ),
    ],
  );
}
