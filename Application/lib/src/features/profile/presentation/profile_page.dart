import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final initials = _buildInitials(auth?.name ?? 'SmartWear Member');

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: SmartWearTypography.headings.copyWith(fontSize: 24),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24).copyWith(bottom: 100),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: SmartWearColors.surface,
                    child: Text(
                      initials,
                      style: SmartWearTypography.headings.copyWith(
                        fontSize: 24,
                        color: SmartWearColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth?.name ?? 'SmartWear Member',
                          style: SmartWearTypography.headings.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          auth?.email ?? 'member@smartwear.com',
                          style: SmartWearTypography.body.copyWith(
                            color: SmartWearColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Grid of Tiles
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _ProfileTile(
                    icon: Icons.local_shipping_outlined,
                    label: 'My Orders',
                    onTap: () {}, // context.push('/orders') // Assuming orders route exists or not used right now
                  ),
                  _ProfileTile(
                    icon: Icons.favorite_border,
                    label: 'Wishlist',
                    onTap: () => context.push('/wishlist'),
                  ),
                  _ProfileTile(
                    icon: Icons.auto_awesome,
                    label: 'AI Style Profile',
                    iconColor: SmartWearColors.secondary,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('AI Style Profile coming soon!'),
                          backgroundColor: SmartWearColors.secondary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  _ProfileTile(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Sign Out
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(authControllerProvider.notifier).signOut();
                    context.go('/sign-in');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SmartWearColors.accent,
                    side: const BorderSide(color: SmartWearColors.accent, width: 1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) {
      return 'S';
    }
    return parts.map((part) => part[0].toUpperCase()).join();
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: SmartWearColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SmartWearColors.divider, width: 0.5),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              icon,
              size: 32,
              color: iconColor ?? SmartWearColors.textPrimary,
            ),
            Text(
              label,
              style: SmartWearTypography.headings.copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
