import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_card.dart';
import 'package:zayyak/features/catalog/presentation/widgets/store_card.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';
import 'package:zayyak/shared/widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final greeting = _greeting(user?.fullName);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.taupe,
          backgroundColor: AppColors.white,
          onRefresh: () async {
            ref
              ..invalidate(catalogProductsProvider)
              ..invalidate(catalogStoresProvider)
              ..invalidate(categoriesProvider);
          },
          child: CustomScrollView(
            slivers: [
              // ── App bar ──────────────────────────────────────────────
              SliverToBoxAdapter(child: _HomeAppBar(greeting: greeting)),

              // ── Promo banner ─────────────────────────────────────────
              const SliverToBoxAdapter(child: _PromoBanner()),

              // ── Categories row ───────────────────────────────────────
              const SliverToBoxAdapter(child: _CategoriesRow()),

              // ── New arrivals ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'وصل حديثاً',
                  actionLabel: 'الكل',
                  onAction: () => context.go(AppRoutes.explore),
                ),
              ),
              SliverToBoxAdapter(
                child: _ProductsCarousel(query: const CatalogQuery(limit: 10)),
              ),

              // ── Featured stores ──────────────────────────────────────
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'محلات مميزة'),
              ),
              const SliverToBoxAdapter(child: _StoresCarousel()),

              // ── All products grid ────────────────────────────────────
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'جميع المنتجات',
                  actionLabel: 'الكل',
                  onAction: () => context.go(AppRoutes.explore),
                ),
              ),
              const SliverToBoxAdapter(child: _AllProductsGrid()),

              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxxl),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(String? name) {
    final hour = DateTime.now().hour;
    final salut = hour < 12
        ? 'صباح الخير'
        : hour < 18
        ? 'مساء الخير'
        : 'مساء النور';
    return name == null ? 'أهلاً بك' : '$salut، ${name.split(' ').first}';
  }
}

// ── App bar ──────────────────────────────────────────────────────────────────

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zayyak',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.taupe,
                    letterSpacing: .5,
                  ),
                ),
                Text(
                  greeting,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const NotificationBell(),
          IconButton(
            onPressed: () => context.go(AppRoutes.explore),
            icon: const Icon(Icons.search_rounded),
            color: AppColors.charcoal,
            iconSize: 24,
          ),
        ],
      ),
    );
  }
}

// ── Promo banner ──────────────────────────────────────────────────────────────

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      height: 176,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.forestDark, AppColors.forest],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            left: 24,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusCircle,
                    ),
                  ),
                  child: const Text(
                    'كولكشن جديد',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'اكتشف أحدث\nالتشكيلات',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'من أفضل المحلات المصرية',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    color: AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Categories ───────────────────────────────────────────────────────────────

class _CategoriesRow extends ConsumerWidget {
  const _CategoriesRow();

  static const _icons = <String, IconData>{
    'رجالي': Icons.man_outlined,
    'حريمي': Icons.woman_outlined,
    'أطفال': Icons.child_care_outlined,
    'أحذية': Icons.hiking_outlined,
    'إكسسوارات': Icons.watch_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider).value ?? const [];

    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final cat = cats[index];
          return GestureDetector(
            onTap: () => context.go('${AppRoutes.explore}?category=${cat.id}'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.taupe.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    _icons[cat.name] ?? Icons.category_outlined,
                    color: AppColors.taupe,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Products carousel ─────────────────────────────────────────────────────────

class _ProductsCarousel extends ConsumerWidget {
  const _ProductsCarousel({required this.query});

  final CatalogQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(catalogProductsProvider(query));

    return SizedBox(
      height: 280,
      child: products.when(
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, __) =>
              const SizedBox(width: 160, child: ProductCardSkeleton()),
        ),
        error: (_, __) => const SizedBox.shrink(),
        data: (items) {
          if (items.isEmpty) return const SizedBox.shrink();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) =>
                ProductCardHorizontal(product: items[index]),
          );
        },
      ),
    );
  }
}

// ── Stores carousel ──────────────────────────────────────────────────────────

class _StoresCarousel extends ConsumerWidget {
  const _StoresCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(catalogStoresProvider);

    return SizedBox(
      height: 170,
      child: stores.when(
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, __) => const SizedBox(
            width: 180,
            child: SkeletonBox(height: 110, radius: AppSpacing.radiusMd),
          ),
        ),
        error: (_, __) => const SizedBox.shrink(),
        data: (items) {
          if (items.isEmpty) return const SizedBox.shrink();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => StoreCard(store: items[index]),
          );
        },
      ),
    );
  }
}

// ── All products grid ─────────────────────────────────────────────────────────

class _AllProductsGrid extends ConsumerWidget {
  const _AllProductsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(
      catalogProductsProvider(const CatalogQuery(limit: 20)),
    );

    return products.when(
      loading: () => const ProductsGridSkeleton(),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.68,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemBuilder: (context, index) => ProductCard(product: items[index]),
          ),
        );
      },
    );
  }
}
