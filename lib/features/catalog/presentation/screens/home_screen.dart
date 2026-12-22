import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_card.dart';
import 'package:zayyak/features/catalog/presentation/widgets/store_card.dart';
import 'package:zayyak/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';
import 'package:zayyak/shared/widgets/section_header.dart';
import 'package:zayyak/shared/widgets/zayyak_network_image.dart';

/// The same query the "new arrivals" carousel, the banner and the grid share,
/// so they cost a single request.
const _latestQuery = CatalogQuery(limit: 20);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: () async {
            ref
              ..invalidate(catalogProductsProvider)
              ..invalidate(catalogStoresProvider)
              ..invalidate(categoriesProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _HomeHeader(greeting: _greeting(user?.fullName)),
              ),
              const SliverToBoxAdapter(child: _SearchEntry()),
              const SliverToBoxAdapter(child: _HeroBanners()),
              const SliverToBoxAdapter(child: _CategoriesRow()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'وصل حديثاً',
                  actionLabel: 'الكل',
                  onAction: () => context.go(AppRoutes.explore),
                ),
              ),
              const SliverToBoxAdapter(
                child: _ProductsCarousel(query: CatalogQuery(limit: 10)),
              ),
              const SliverToBoxAdapter(child: _TopRatedSection()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'محلات مميزة',
                  actionLabel: 'عرض الكل',
                  onAction: () => context.push(AppRoutes.shops),
                ),
              ),
              const SliverToBoxAdapter(child: _StoresCarousel()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'كل المنتجات',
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

// ── header ────────────────────────────────────────────────────────────────

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Zayyak',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.forest,
                    letterSpacing: .6,
                    height: 1.2,
                  ),
                ),
                Text(
                  greeting,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12.5,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'السلة',
            // go(): the cart is a tab inside the shell, never push it.
            onPressed: () => context.go(AppRoutes.cart),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const NotificationBell(),
        ],
      ),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: GestureDetector(
        onTap: () => context.go(AppRoutes.explore),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.secondaryText,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                'ابحث عن منتج أو محل…',
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 14,
                  color: AppColors.mutedGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── hero banners ──────────────────────────────────────────────────────────

class _HeroBanners extends ConsumerStatefulWidget {
  const _HeroBanners();

  @override
  ConsumerState<_HeroBanners> createState() => _HeroBannersState();
}

class _HeroBannersState extends ConsumerState<_HeroBanners> {
  final _controller = PageController(viewportFraction: 0.92);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The first banner uses a real product photo (no stock imagery, no
    // invented offers).
    final firstPhoto = ref
        .watch(catalogProductsProvider(_latestQuery))
        .value
        ?.firstOrNull
        ?.coverImage;

    final banners = [
      _Banner(
        label: 'NEW COLLECTION',
        title: 'اكتشف أحدث التشكيلات',
        subtitle: 'من أفضل المحلات المصرية',
        cta: 'تسوّق الآن',
        imageUrl: firstPhoto,
        onTap: () => context.go(AppRoutes.explore),
      ),
      _Banner(
        label: 'SELECTED STORES',
        title: 'محلات مصرية مختارة',
        subtitle: 'تصفّح تشكيلة كل محل على حدة',
        cta: 'استعرض المحلات',
        onTap: () => context.push(AppRoutes.shops),
      ),
      _Banner(
        label: 'FROM THE STORE TO YOUR DOOR',
        title: 'من المحل لحد باب بيتك',
        subtitle: 'كل محل بيجهّز طلبك ويوصّله بنفسه',
        cta: 'ابدأ التسوق',
        onTap: () => context.go(AppRoutes.explore),
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 196,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => banners[i],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _index ? AppColors.forest : AppColors.border,
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusCircle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.onTap,
    this.imageUrl,
  });

  final String label;
  final String title;
  final String subtitle;
  final String cta;
  final VoidCallback onTap;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final photo = imageUrl;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [AppColors.forestDark, AppColors.forest],
                  ),
                ),
              ),
              if (photo != null) ...[
                ZayyakNetworkImage(url: photo),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        AppColors.forestDark.withValues(alpha: 0.92),
                        AppColors.forestDark.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                ),
              ],
              // fine gold frame: the only decoration
              Padding(
                padding: const EdgeInsets.all(8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMd + 2,
                    ),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FractionallySizedBox(
                  widthFactor: 0.72,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.6,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ivory,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 12.5,
                          color: AppColors.ivory.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ivory,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusCircle,
                          ),
                        ),
                        child: Text(
                          cta,
                          style: const TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── categories ────────────────────────────────────────────────────────────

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
    if (cats.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
          0,
        ),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 18),
        itemBuilder: (context, index) {
          final cat = cats[index];
          return GestureDetector(
            onTap: () =>
                context.go('${AppRoutes.explore}?category=${cat.id}'),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    _icons[cat.name] ?? Icons.category_outlined,
                    color: AppColors.forest,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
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

// ── product sections ──────────────────────────────────────────────────────

const double _carouselHeight = 318;

class _ProductsCarousel extends ConsumerWidget {
  const _ProductsCarousel({required this.query});

  final CatalogQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(catalogProductsProvider(query));

    return SizedBox(
      height: _carouselHeight,
      child: products.when(
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => const SizedBox(
            width: ProductCardHorizontal.width,
            child: ProductCardSkeleton(),
          ),
        ),
        error: (_, __) => const SizedBox.shrink(),
        data: (items) {
          if (items.isEmpty) return const SizedBox.shrink();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                ProductCardHorizontal(product: items[index]),
          );
        },
      ),
    );
  }
}

/// Products customers rated best. Derived from the latest products already
/// loaded (no extra request); hidden until some product has reviews.
class _TopRatedSection extends ConsumerWidget {
  const _TopRatedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(catalogProductsProvider(_latestQuery)).value;
    if (items == null) return const SizedBox.shrink();

    final rated = items.where((p) => p.reviewCount > 0).toList()
      ..sort((a, b) {
        final byRating = b.avgRating.compareTo(a.avgRating);
        return byRating != 0 ? byRating : b.reviewCount.compareTo(a.reviewCount);
      });
    if (rated.isEmpty) return const SizedBox.shrink();

    final top = rated.take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'الأعلى تقييماً',
          subtitle: 'حسب تقييمات العملاء',
        ),
        SizedBox(
          height: _carouselHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: top.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                ProductCardHorizontal(product: top[index]),
          ),
        ),
      ],
    );
  }
}

class _StoresCarousel extends ConsumerWidget {
  const _StoresCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(catalogStoresProvider);

    return SizedBox(
      height: 196,
      child: stores.when(
        loading: () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => const SizedBox(
            width: StoreCard.width,
            child: SkeletonBox(height: 180, radius: AppSpacing.radiusLg),
          ),
        ),
        error: (_, __) => const SizedBox.shrink(),
        data: (items) {
          if (items.isEmpty) return const SizedBox.shrink();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) => Align(
              alignment: Alignment.topCenter,
              child: StoreCard(store: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _AllProductsGrid extends ConsumerWidget {
  const _AllProductsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(catalogProductsProvider(_latestQuery));

    return products.when(
      loading: () => const ProductsGridSkeleton(),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.checkroom_outlined,
            title: 'لا توجد منتجات بعد',
            subtitle: 'ستظهر هنا المنتجات فور إضافتها من المحلات',
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: ProductCard.gridAspectRatio,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.lg,
            ),
            itemBuilder: (context, index) =>
                ProductCard(product: items[index]),
          ),
        );
      },
    );
  }
}
