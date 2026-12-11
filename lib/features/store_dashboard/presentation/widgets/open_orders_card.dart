import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/store_dashboard/domain/entities/store_dashboard.dart';

/// Orders that are waiting for the owner to act, whatever their date.
class OpenOrdersCard extends StatelessWidget {
  const OpenOrdersCard({required this.open, super.key});

  final OpenOrders open;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.storeOrders),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: open.pending > 0 ? AppColors.warning : AppColors.divider,
            width: open.pending > 0 ? 1.5 : .8,
          ),
        ),
        child: open.total == 0
            ? const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: AppColors.success),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'لا توجد طلبات تنتظر إجراء منك',
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  _Step(
                    value: open.pending,
                    label: 'بانتظار التأكيد',
                    color: AppColors.statusPending,
                  ),
                  _Step(
                    value: open.confirmed,
                    label: 'بانتظار الشحن',
                    color: AppColors.statusConfirmed,
                  ),
                  _Step(
                    value: open.shipped,
                    label: 'في الطريق',
                    color: AppColors.statusShipped,
                  ),
                ],
              ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.value, required this.label, required this.color});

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
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: value == 0 ? AppColors.lightText : color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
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
