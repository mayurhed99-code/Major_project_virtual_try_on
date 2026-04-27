import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../features/auth/presentation/sign_in_page.dart';
import '../../features/cart/presentation/cart_page.dart';
import '../../features/cart/presentation/checkout_page.dart';
import '../../features/catalog/presentation/pages/home_page.dart';
import '../../features/catalog/presentation/pages/product_detail_page.dart';
import '../../features/catalog/presentation/pages/product_listing_page.dart';
import '../../features/catalog/presentation/pages/search_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/orders/presentation/order_detail_page.dart';
import '../../features/orders/presentation/order_history_page.dart';
import '../../features/orders/presentation/payment_status_page.dart';
import '../../features/profile/domain/profile_models.dart';
import '../../features/profile/presentation/pages/address_book_page.dart';
import '../../features/profile/presentation/pages/address_form_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/shell/presentation/shell_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/wishlist/presentation/wishlist_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashGatePage(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            ShellPage(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomePage()),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchPage(),
          ),
          GoRoute(
            path: '/wishlist',
            builder: (context, state) => const WishlistPage(),
          ),
          GoRoute(path: '/cart', builder: (context, state) => const CartPage()),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/listing',
        builder: (context, state) => ProductListingPage(
          initialCategory: state.uri.queryParameters['category'],
          initialSearch: state.uri.queryParameters['search'],
        ),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) =>
            ProductDetailPage(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderHistoryPage(),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) =>
            OrderDetailPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/payment-status/:id',
        builder: (context, state) =>
            PaymentStatusPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/addresses',
        builder: (context, state) => const AddressBookPage(),
      ),
      GoRoute(
        path: '/address-form',
        builder: (context, state) =>
            AddressFormPage(initialAddress: state.extra as AppAddress?),
      ),
    ],
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isSignedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/sign-in';
      final isSplash = state.matchedLocation == '/splash';

      if (isLoading) {
        return isSplash ? null : '/splash';
      }

      if (!isSignedIn) {
        return isAuthRoute ? null : '/sign-in';
      }

      if (isSplash || isAuthRoute) {
        return '/';
      }

      return null;
    },
  );
});

class SplashGatePage extends StatelessWidget {
  const SplashGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SplashPage();
  }
}
