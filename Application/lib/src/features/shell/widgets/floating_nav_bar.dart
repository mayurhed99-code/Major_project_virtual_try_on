import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';

class FloatingNavBar extends ConsumerWidget {
  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartControllerProvider).valueOrNull ?? [];
    final cartCount = cartItems.length;

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 12,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.88,
          height: DesignConstants.navBarHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DesignConstants.navBarCornerRadius),
            boxShadow: DesignConstants.shadowsNavBar,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(DesignConstants.navBarCornerRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: SmartWearColors.cardColor.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(DesignConstants.navBarCornerRadius),
                  border: Border.all(
                    color: SmartWearColors.divider.withValues(alpha: 0.5),
                    width: 0.5,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      unselectedIcon: Icons.home_outlined,
                      label: 'Home',
                      isSelected: selectedIndex == 0,
                      onTap: () => onDestinationSelected(0),
                    ),
                    _NavItem(
                      icon: Icons.search_rounded,
                      unselectedIcon: Icons.search,
                      label: 'Search',
                      isSelected: selectedIndex == 1,
                      onTap: () => onDestinationSelected(1),
                    ),
                    _NavItem(
                      icon: Icons.favorite_rounded,
                      unselectedIcon: Icons.favorite_border_rounded,
                      label: 'Wishlist',
                      isSelected: selectedIndex == 2,
                      onTap: () => onDestinationSelected(2),
                    ),
                    _NavItem(
                      icon: Icons.shopping_bag_rounded,
                      unselectedIcon: Icons.shopping_bag_outlined,
                      label: 'Cart',
                      isSelected: selectedIndex == 3,
                      badgeCount: cartCount,
                      onTap: () => onDestinationSelected(3),
                    ),
                    _NavItem(
                      icon: Icons.person_rounded,
                      unselectedIcon: Icons.person_outline_rounded,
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

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.unselectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData unselectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignConstants.animationFast,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: DesignConstants.curveSmooth),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: DesignConstants.animationFast,
          curve: DesignConstants.curveSmooth,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: widget.isSelected
              ? BoxDecoration(
                  color: SmartWearColors.badgeBg,
                  borderRadius: BorderRadius.circular(DesignConstants.radiusPill),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: DesignConstants.animationFast,
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: Icon(
                      widget.isSelected ? widget.icon : widget.unselectedIcon,
                      key: ValueKey<bool>(widget.isSelected),
                      color: widget.isSelected
                          ? SmartWearColors.primary
                          : SmartWearColors.iconDefault,
                      size: 22,
                    ),
                  ),
                  if (widget.badgeCount > 0)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: const BoxDecoration(
                          color: SmartWearColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${widget.badgeCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              if (widget.isSelected) ...[
                const SizedBox(height: 2),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: SmartWearColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
