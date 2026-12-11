import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/admin/domain/entities/admin_dashboard.dart';

/// The latest events on the platform (orders, stores, subscription payments,
/// reviews), newest first.
class ActivityFeed extends StatelessWidget {
  const ActivityFeed({required this.items, super.key});

  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Text(
            'لا يوجد نشاط بعد',
            style: TextStyle(fontFamily: AppFonts.family, color: AppColors.mutedText),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider, width: .8),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 64),
            _ActivityRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final ActivityItem item;

  (IconData, Color) get _style => switch (item.type) {
        ActivityType.order => (Icons.receipt_long_rounded, AppColors.info),
        ActivityType.store => (Icons.storefront_rounded, AppColors.taupe),
        ActivityType.subscriptionPayment =>
          (Icons.payments_rounded, AppColors.success),
        ActivityType.review =>
          (Icons.star_rounded, const Color(0xFFF5A623)),
      };

  String get _title {
    final person = item.personName;
    return switch (item.type) {
      ActivityType.order =>
        'طلب جديد${person == null ? '' : ' من $person'} في ${item.storeName}',
      ActivityType.store => 'طلب انضمام: ${item.storeName}'
          '${person == null || person.isEmpty ? '' : ' ($person)'}',
      ActivityType.subscriptionPayment =>
        'دفعة اشتراك لمحل ${item.storeName}',
      ActivityType.review =>
        '${person == null || person.isEmpty ? 'عميل' : person} قيّم منتجاً في '
            '${item.storeName}${item.rating == null ? '' : ' (${item.rating} ★)'}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;
    final amount = item.amount;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                    height: 1.4,
                  ),
                ),
                Text(
                  formatDateTime(item.at),
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 11,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (amount != null)
            Text(
              formatMoney(amount),
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
        ],
      ),
    );
  }
}
