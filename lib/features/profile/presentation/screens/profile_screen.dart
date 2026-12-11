import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('حسابي'),
        backgroundColor: AppColors.cream,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Avatar card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.divider, width: .8),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.taupe.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      (user?.fullName.isNotEmpty == true)
                          ? user!.fullName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.taupe,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'مستخدم',
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      if (user?.phone != null)
                        Text(
                          user!.phone!,
                          style: const TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 13,
                            color: AppColors.mutedText,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          _ProfileSection(
            items: [
              _ProfileItem(
                icon: Icons.location_on_outlined,
                label: 'عناويني',
                onTap: () => context.push(AppRoutes.addresses),
              ),
              _ProfileItem(
                icon: Icons.receipt_long_outlined,
                label: 'طلباتي',
                onTap: () => context.go(AppRoutes.orders),
              ),
              _ProfileItem(
                icon: Icons.shopping_cart_outlined,
                label: 'سلتي',
                onTap: () => context.go(AppRoutes.cart),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          _ProfileSection(
            items: [
              _ProfileItem(
                icon: Icons.storefront_outlined,
                label: 'افتح متجرك على Zayyak',
                onTap: () => context.go(AppRoutes.storeRegister),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          _ProfileSection(
            items: [
              _ProfileItem(
                icon: Icons.logout_rounded,
                label: 'تسجيل الخروج',
                color: AppColors.error,
                onTap: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          Center(
            child: Text(
              'Zayyak v1.0',
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 11,
                color: AppColors.lightText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.items});

  final List<_ProfileItem> items;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.divider, width: .8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            items[i],
          ],
        ],
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.charcoal;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Icon(icon, size: 18, color: c),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: c,
        ),
      ),
      trailing: color == null
          ? const Icon(Icons.chevron_left, color: AppColors.mutedText, size: 18)
          : null,
    );
  }
}
