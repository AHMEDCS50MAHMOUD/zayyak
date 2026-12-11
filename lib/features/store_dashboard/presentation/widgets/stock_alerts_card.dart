import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';

/// Out-of-stock and low-stock variants (3 pieces or fewer) of active products.
class StockAlertsCard extends StatelessWidget {
  const StockAlertsCard({required this.stock, super.key});

  final StockSummary stock;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.storeProducts),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Stat(
                  value: stock.outOfStock,
                  label: 'نفد',
                  color: AppColors.error,
                ),
                _Stat(
                  value: stock.lowStock,
                  label: 'مخزون منخفض',
                  color: AppColors.warning,
                ),
                _Stat(
                  value: stock.totalUnits,
                  label: 'إجمالي القطع',
                  color: AppColors.charcoal,
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            if (!stock.hasAlerts)
              const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'مخزونك سليم، لا توجد تنبيهات',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              )
            else ...[
              for (final item in stock.items) _ItemRow(item: item),
              if (stock.outOfStock + stock.lowStock > stock.items.length)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'و${stock.outOfStock + stock.lowStock - stock.items.length} '
                    'خيار آخر، افتح المنتجات للتفاصيل',
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 4),
            const Text(
              'المنتجات المفعّلة فقط',
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 10,
                color: AppColors.lightText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            formatCount(value),
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 11,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final StockItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.isOut ? AppColors.error : AppColors.warning;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  '${item.color} · ${item.size}',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 11,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              item.isOut ? 'نفد' : 'متبقي ${item.stock}',
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
