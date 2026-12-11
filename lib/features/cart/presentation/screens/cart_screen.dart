import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';
import 'package:zayyak/shared/widgets/quantity_selector.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final ctrl = ref.read(cartControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text('سلتي (${cart.itemCount})'),
        backgroundColor: AppColors.cream,
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('تفريغ السلة'),
                    content: const Text('هل تريد حذف جميع المنتجات؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('إلغاء'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('تفريغ'),
                      ),
                    ],
                  ),
                );
                if (ok == true) await ctrl.clear();
              },
              child: const Text('تفريغ',
                  style: TextStyle(fontFamily: AppFonts.family, color: AppColors.error)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'سلتك فارغة',
              subtitle: 'أضف منتجاتك المفضلة ابدأ التسوق',
              actionLabel: 'تصفح المنتجات',
              onAction: () => context.go(AppRoutes.home),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    children: [
                      for (final entry in cart.byStore.entries) ...[
                        _StoreGroupHeader(storeName: entry.value.first.storeName),
                        const SizedBox(height: AppSpacing.sm),
                        for (final item in entry.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: _CartItemCard(
                              item: item,
                              onQuantityChanged: (q) =>
                                  ctrl.setQuantity(item.variantId, q),
                              onRemove: () => ctrl.remove(item.variantId),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                _CartSummary(
                  subtotal: cart.subtotal,
                  onCheckout: () => context.push(AppRoutes.checkout),
                ),
              ],
            ),
    );
  }
}

class _StoreGroupHeader extends StatelessWidget {
  const _StoreGroupHeader({required this.storeName});
  final String storeName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.storefront_outlined, size: 16, color: AppColors.taupe),
        const SizedBox(width: AppSpacing.xs),
        Text(
          storeName,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.taupe,
          ),
        ),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: SizedBox(
              width: 80,
              height: 95,
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Image.network(
                        item.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const _CartItemPlaceholder(),
                      ),
                    )
                  : const _CartItemPlaceholder(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.charcoal,
                          height: 1.4,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onRemove,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.color} · ${item.size}',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    QuantitySelector(
                      value: item.quantity,
                      max: item.maxQuantity,
                      onChanged: onQuantityChanged,
                    ),
                    Text(
                      _fmt(item.lineTotal),
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    return '$s ج.م';
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.subtotal, required this.onCheckout});

  final double subtotal;
  final VoidCallback onCheckout;

  String _fmt(double v) {
    final s = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    return '$s ج.م';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider, width: .8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('إجمالي المنتجات',
                  style: TextStyle(fontFamily: AppFonts.family, fontSize: 14,
                      color: AppColors.mutedText)),
              Text(_fmt(subtotal),
                  style: const TextStyle(fontFamily: AppFonts.family, fontSize: 16,
                      fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'رسوم الشحن وكود الخصم يُحسبان في الخطوة التالية',
            style: TextStyle(fontFamily: AppFonts.family, fontSize: 11,
                color: AppColors.mutedText),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'إتمام الطلب',
            onPressed: onCheckout,
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
          ),
        ],
      ),
    );
  }
}

class _CartItemPlaceholder extends StatelessWidget {
  const _CartItemPlaceholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: Icon(Icons.image_outlined, size: 24, color: AppColors.border),
        ),
      );
}
