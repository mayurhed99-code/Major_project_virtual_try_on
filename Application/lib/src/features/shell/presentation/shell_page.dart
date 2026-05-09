import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/smartwear_colors.dart';
import '../../../core/widgets/network_status_banner.dart';
import '../widgets/floating_nav_bar.dart';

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

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              const NetworkStatusBanner(),
              Expanded(child: child),
            ],
          ),
          FloatingNavBar(
            selectedIndex: index,
            onDestinationSelected: (selected) =>
                context.go(destinations[selected]),
          ),
        ],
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
