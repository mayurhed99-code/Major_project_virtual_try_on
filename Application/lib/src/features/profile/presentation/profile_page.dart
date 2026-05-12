import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final name = auth?.name ?? 'SmartWear Member';
    final email = auth?.email ?? 'member@smartwear.com';
    final initials = _buildInitials(name);

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      appBar: AppBar(
        title: Text('Profile', style: SmartWearTypography.headings.copyWith(fontSize: 22)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24).copyWith(bottom: 100),
          child: Column(children: [
            // Avatar
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SmartWearColors.primaryGradient,
                boxShadow: DesignConstants.shadowsButton),
              child: Center(child: Text(initials, style: SmartWearTypography.headings.copyWith(fontSize: 26, color: Colors.white))),
            ),
            const SizedBox(height: 16),
            Text(name, style: SmartWearTypography.headings.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(email, style: SmartWearTypography.body.copyWith(color: SmartWearColors.textSecondary)),
            const SizedBox(height: 32),

            // Options
            _ProfileOption(icon: Icons.local_shipping_outlined, label: 'My Orders', onTap: () => context.push('/orders')),
            _ProfileOption(icon: Icons.favorite_border_rounded, label: 'Wishlist', onTap: () => context.go('/wishlist')),
            _ProfileOption(icon: Icons.location_on_outlined, label: 'Addresses', onTap: () => context.push('/addresses')),
            _ProfileOption(icon: Icons.camera_alt_outlined, label: 'Try On', subtitle: 'Virtual fitting room', onTap: () {}),
            _ProfileOption(icon: Icons.notifications_none_rounded, label: 'Notifications', onTap: () => context.push('/notifications')),
            _ProfileOption(icon: Icons.settings_outlined, label: 'Settings', onTap: () {}),

            const SizedBox(height: 32),
            // Sign Out
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () { ref.read(authControllerProvider.notifier).signOut(); context.go('/sign-in'); },
              style: OutlinedButton.styleFrom(
                foregroundColor: SmartWearColors.error,
                side: const BorderSide(color: SmartWearColors.error, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius))),
              child: const Text('Sign Out'),
            )),
          ]),
        ),
      ),
    );
  }

  String _buildInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2).toList();
    if (parts.isEmpty) return 'S';
    return parts.map((p) => p[0].toUpperCase()).join();
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.label, required this.onTap, this.subtitle});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: SmartWearColors.cardColor,
            borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
            boxShadow: DesignConstants.shadowsSubtle),
          child: Row(children: [
            Container(width: 40, height: 40,
              decoration: BoxDecoration(color: SmartWearColors.backgroundWarm, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: SmartWearColors.primary)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: SmartWearTypography.label.copyWith(fontSize: 15)),
              if (subtitle != null) Text(subtitle!, style: SmartWearTypography.caption.copyWith(fontSize: 12)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: SmartWearColors.textCaption),
          ]),
        ),
      ),
    );
  }
}
