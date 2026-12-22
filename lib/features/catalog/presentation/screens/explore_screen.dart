import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_card.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';
import 'package:zayyak/shared/widgets/custom_search_bar.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({this.initialCategoryId, super.key});

  final String? initialCategoryId;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  CatalogQuery get _query => CatalogQuery(
        search: _search.isEmpty ? null : _search,
        categoryId: _categoryId,
      );

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final products = ref.watch(catalogProductsProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: CustomSearchBar(
            controller: _searchCtrl,
            hint: 'ابحث عن منتج أو محل...',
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
        toolbarHeight: 64,
      ),
      body: Column(
        children: [
          // Category filter chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              children: [
                _FilterChip(
                  label: 'الكل',
                  selected: _categoryId == null,
                  onTap: () => setState(() => _categoryId = null),
                ),
                for (final cat in categories) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: cat.name,
                    selected: _categoryId == cat.id,
                    onTap: () => setState(() => _categoryId = cat.id),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: products.when(
              loading: () => const ProductsGridSkeleton(),
              error: (error, _) => EmptyState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر التحميل',
                subtitle: error.toString(),
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(catalogProductsProvider(_query)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا توجد نتائج',
                    subtitle: 'جرّب كلمة بحث مختلفة أو قسم آخر',
                    actionLabel: 'مسح الفلتر',
                    onAction: () {
                      _searchCtrl.clear();
                      setState(() {
                        _search = '';
                        _categoryId = null;
                      });
                    },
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
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xxxl,
                    ),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCircle),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.white : AppColors.charcoal,
          ),
        ),
      ),
    );
  }
}
