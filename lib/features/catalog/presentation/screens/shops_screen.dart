import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/store_card.dart';
import 'package:zayyak/shared/widgets/custom_search_bar.dart';
import 'package:zayyak/shared/widgets/empty_state.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';

/// Every active store, with a search by name or city.
class ShopsScreen extends ConsumerStatefulWidget {
  const ShopsScreen({super.key});

  @override
  ConsumerState<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends ConsumerState<ShopsScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(catalogStoresProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المحلات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: CustomSearchBar(
              controller: _controller,
              hint: 'ابحث باسم المحل أو المدينة',
              onChanged: (value) => setState(() => _query = value.trim()),
              onClear: () {
                _controller.clear();
                setState(() => _query = '');
              },
            ),
          ),
          Expanded(
            child: stores.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: 4,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, __) => const SkeletonBox(
                  height: 120,
                  radius: AppSpacing.radiusLg,
                ),
              ),
              error: (error, _) => EmptyState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر تحميل المحلات',
                subtitle: error.toString(),
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(catalogStoresProvider),
              ),
              data: (all) {
                final q = _query.toLowerCase();
                final items = q.isEmpty
                    ? all
                    : all
                        .where(
                          (s) =>
                              s.name.toLowerCase().contains(q) ||
                              s.city.toLowerCase().contains(q),
                        )
                        .toList();
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.storefront_outlined,
                    title: q.isEmpty ? 'لا توجد محلات بعد' : 'لا توجد نتائج',
                    subtitle: q.isEmpty ? null : 'جرّب اسماً أو مدينة أخرى',
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(catalogStoresProvider);
                    await ref.read(catalogStoresProvider.future);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xxxl,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) =>
                        StoreListCard(store: items[index]),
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
