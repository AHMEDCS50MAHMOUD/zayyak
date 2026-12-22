import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_card.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/shared/widgets/custom_search_bar.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';

class StorePageScreen extends ConsumerStatefulWidget {
  const StorePageScreen({required this.store, super.key});
  final Store store;

  @override
  ConsumerState<StorePageScreen> createState() => _StorePageScreenState();
}

class _StorePageScreenState extends ConsumerState<StorePageScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  CatalogQuery get _query => CatalogQuery(
        storeId: widget.store.id,
        search: _search.isEmpty ? null : _search,
      );

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final products = ref.watch(catalogProductsProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          // ── Store hero ──────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: AppColors.darkSection,
            foregroundColor: AppColors.white,
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                store.name,
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: AppColors.darkSection),
                  // Decorative pattern
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 50,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ── Store info ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.taupe),
                      const SizedBox(width: 4),
                      Text(store.city,
                          style: const TextStyle(fontFamily: AppFonts.family,
                              fontSize: 13, color: AppColors.mutedText)),
                      const SizedBox(width: AppSpacing.md),
                      const Icon(Icons.local_shipping_outlined,
                          size: 16, color: AppColors.taupe),
                      const SizedBox(width: 4),
                      Text(
                        store.shippingFee == 0
                            ? 'شحن مجاني'
                            : 'شحن ${store.shippingFee.toInt()} ج.م',
                        style: const TextStyle(fontFamily: AppFonts.family,
                            fontSize: 13, color: AppColors.mutedText),
                      ),
                    ],
                  ),
                  if (store.description != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      store.description!,
                      style: const TextStyle(fontFamily: AppFonts.family,
                          fontSize: 13, color: AppColors.mutedText, height: 1.6),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // ── Search ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: CustomSearchBar(
                controller: _searchCtrl,
                hint: 'ابحث في ${store.name}...',
                onSubmitted: (v) => setState(() => _search = v.trim()),
                onChanged: (v) {
                  if (v.isEmpty) setState(() => _search = '');
                },
                onClear: () {
                  _searchCtrl.clear();
                  setState(() => _search = '');
                },
              ),
            ),
          ),
        ],
        body: products.when(
          loading: () => const ProductsGridSkeleton(),
          error: (e, _) => EmptyState(
            icon: Icons.wifi_off_outlined,
            title: 'تعذر التحميل',
            actionLabel: 'إعادة المحاولة',
            onAction: () => ref.invalidate(catalogProductsProvider(_query)),
          ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                icon: Icons.checkroom_outlined,
                title: _search.isNotEmpty ? 'لا توجد نتائج' : 'لا توجد منتجات بعد',
                subtitle: _search.isNotEmpty ? 'جرّب كلمة بحث مختلفة' : null,
              );
            }
            return RefreshIndicator(
              color: AppColors.taupe,
              onRefresh: () async {
                ref.invalidate(catalogProductsProvider(_query));
                await ref.read(catalogProductsProvider(_query).future);
              },
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 0, AppSpacing.md, AppSpacing.xxxl),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: ProductCard.gridAspectRatio,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemBuilder: (context, index) =>
                    ProductCard(product: items[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}
