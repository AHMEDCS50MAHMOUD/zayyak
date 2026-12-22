import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/shared/widgets/store_monogram.dart';

void _openStore(BuildContext context, Store store) =>
    context.push(AppRoutes.shop, extra: store);

/// Carousel card: a green cover band, the store's monogram overlapping it,
/// then the name, city and shipping.
class StoreCard extends StatelessWidget {
  const StoreCard({required this.store, super.key});

  final Store store;

  static const double width = 204;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openStore(context, store),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverBand(name: store.name),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 30, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _CityLine(city: store.city),
                  const SizedBox(height: 10),
                  ShippingChip(fee: store.shippingFee),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Row card for the shops list.
class StoreListCard extends StatelessWidget {
  const StoreListCard({required this.store, super.key});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final description = store.description;
    return GestureDetector(
      onTap: () => _openStore(context, store),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.divider, width: .8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoreMonogram(name: store.name, size: 56),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _CityLine(city: store.city),
                  if (description != null && description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  ShippingChip(fee: store.shippingFee),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Free shipping" / "Shipping 30 EGP" pill (forest on a pale green tint).
class ShippingChip extends StatelessWidget {
  const ShippingChip({required this.fee, super.key});

  final double fee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.forestTint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_shipping_outlined,
            size: 13,
            color: AppColors.forest,
          ),
          const SizedBox(width: 5),
          Text(
            fee == 0 ? 'شحن مجاني' : 'الشحن ${formatMoney(fee)}',
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
        ],
      ),
    );
  }
}

class _CityLine extends StatelessWidget {
  const _CityLine({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 13,
          color: AppColors.secondaryText,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            city,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _CoverBand extends StatelessWidget {
  const _CoverBand({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.forestDark, AppColors.forest],
              ),
            ),
          ),
          PositionedDirectional(
            end: -18,
            top: -26,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 14,
            bottom: -24,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
              ),
              child: StoreMonogram(name: name, size: 46),
            ),
          ),
        ],
      ),
    );
  }
}
