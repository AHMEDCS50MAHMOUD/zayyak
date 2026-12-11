import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';

class AddressTile extends StatelessWidget {
  const AddressTile({
    required this.address,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
    this.isSelected = false,
    super.key,
  });

  final CustomerAddress address;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onSetDefault;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.taupe : AppColors.divider,
            width: isSelected ? 2 : .8,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (isSelected ? AppColors.taupe : AppColors.mutedText)
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconFor(address.label),
                color: isSelected ? AppColors.taupe : AppColors.mutedText,
                size: 20,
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
                        address.label,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.taupe.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'الافتراضي',
                            style: TextStyle(
                              fontFamily: AppFonts.family,
                              fontSize: 10,
                              color: AppColors.taupe,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (address.hasGps) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.location_on_rounded,
                            size: 14, color: AppColors.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address.fullDisplay,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      color: AppColors.mutedText,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    address.phone,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') onEdit?.call();
                  if (v == 'delete') onDelete?.call();
                  if (v == 'default') onSetDefault?.call();
                },
                itemBuilder: (_) => [
                  if (onEdit != null)
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                  if (!address.isDefault && onSetDefault != null)
                    const PopupMenuItem(
                      value: 'default',
                      child: Text('تعيين كافتراضي'),
                    ),
                  if (onDelete != null)
                    const PopupMenuItem(value: 'delete', child: Text('حذف')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String label) => switch (label) {
        'المنزل'   => Icons.home_outlined,
        'العمل'    => Icons.work_outline_rounded,
        _          => Icons.location_on_outlined,
      };
}
