import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/theme/smartwear_colors.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: SmartWearColors.divider, width: 0.5),
            color: Colors.transparent,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: SmartWearColors.surface.withValues(alpha: 0.8),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Icons.home_filled,
                      unselectedIcon: Icons.home_outlined,
                      label: 'Feed',
                      isSelected: selectedIndex == 0,
                      onTap: () => onDestinationSelected(0),
                    ),
                    _NavItem(
                      icon: Icons.search,
                      unselectedIcon: Icons.search_outlined,
                      label: 'Search',
                      isSelected: selectedIndex == 1,
                      onTap: () => onDestinationSelected(1),
                    ),
                    _NavItem(
                      icon: Icons.auto_awesome,
                      unselectedIcon: Icons.auto_awesome_outlined,
                      label: 'AI Pick',
                      isSelected: selectedIndex == 2,
                      isCenter: true,
                      onTap: () => onDestinationSelected(2),
                    ),
                    _NavItem(
                      icon: Icons.shopping_bag,
                      unselectedIcon: Icons.shopping_bag_outlined,
                      label: 'Cart',
                      isSelected: selectedIndex == 3,
                      onTap: () => onDestinationSelected(3),
                    ),
                    _NavItem(
                      icon: Icons.person,
                      unselectedIcon: Icons.person_outline,
                      label: 'Profile',
                      isSelected: selectedIndex == 4,
                      onTap: () => onDestinationSelected(4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.unselectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isCenter = false,
  });

  final IconData icon;
  final IconData unselectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isCenter;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                isSelected ? icon : unselectedIcon,
                key: ValueKey<bool>(isSelected),
                color: isSelected
                    ? SmartWearColors.secondary
                    : Colors.white.withValues(alpha: 0.6),
                size: isCenter ? 26 : 22,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: SmartWearColors.secondary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
