import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/widgets/network_status_banner.dart';

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destinations = <String>[
      '/',
      '/search',
      '/wishlist',
      '/cart',
      '/profile',
    ];
    final index = _locationToIndex(location);
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          const NetworkStatusBanner(),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (selected) =>
                context.go(destinations[selected]),
            elevation: 0,
            backgroundColor: Colors.transparent,
            indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(
                  index == 0 ? Icons.home : Icons.home_outlined,
                  size: 24,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  index == 1 ? Icons.search : Icons.search_outlined,
                  size: 24,
                ),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(
                  index == 2 ? Icons.favorite : Icons.favorite_border,
                  size: 24,
                ),
                label: 'Wishlist',
              ),
              NavigationDestination(
                icon: Icon(
                  index == 3 ? Icons.shopping_bag : Icons.shopping_bag_outlined,
                  size: 24,
                ),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(
                  index == 4 ? Icons.person : Icons.person_outlined,
                  size: 24,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _locationToIndex(String currentLocation) {
    if (currentLocation.startsWith('/search')) {
      return 1;
    }
    if (currentLocation.startsWith('/wishlist')) {
      return 2;
    }
    if (currentLocation.startsWith('/cart')) {
      return 3;
    }
    if (currentLocation.startsWith('/profile')) {
      return 4;
    }
    return 0;
  }
}
