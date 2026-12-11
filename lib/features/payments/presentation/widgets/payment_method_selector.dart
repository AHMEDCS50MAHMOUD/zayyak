import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/payments/domain/entities/payment_method.dart';

/// Shows two selectable cards for cash vs online payment.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'طريقة الدفع',
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MethodCard(
          method: PaymentMethod.cash,
          icon: Icons.payments_outlined,
          title: 'الدفع عند الاستلام',
          subtitle: 'ادفع نقداً عند استلام طلبك',
          isSelected: selected == PaymentMethod.cash,
          onTap: () => onChanged(PaymentMethod.cash),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MethodCard(
          method: PaymentMethod.online,
          icon: Icons.credit_card_outlined,
          title: 'الدفع أونلاين',
          subtitle: 'بطاقة بنكية أو محفظة إلكترونية',
          isSelected: selected == PaymentMethod.online,
          onTap: () => onChanged(PaymentMethod.online),
          comingSoon: true,
        ),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.method,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.comingSoon = false,
  });

  final PaymentMethod method;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: comingSoon ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.taupe : AppColors.border,
            width: isSelected ? 2 : .8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (isSelected ? AppColors.taupe : AppColors.mutedText)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.taupe : AppColors.mutedText,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: comingSoon
                              ? AppColors.mutedText
                              : AppColors.charcoal,
                        ),
                      ),
                      if (comingSoon) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.taupe.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'قريباً',
                            style: TextStyle(
                                fontFamily: AppFonts.family,
                                fontSize: 10,
                                color: AppColors.taupe,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected && !comingSoon)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.taupe, size: 22)
            else
              Icon(
                Icons.radio_button_unchecked_rounded,
                color: comingSoon ? AppColors.border : AppColors.mutedText,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
