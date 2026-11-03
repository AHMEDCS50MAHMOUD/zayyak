import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_grid.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';

enum _MenuAction { orders, openStore, signOut }

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Zayyak'),
          actions: [
            IconButton(
              tooltip: 'السلة',
              icon: Badge(
                isLabelVisible: cart.itemCount > 0,
                label: Text('${cart.itemCount}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              onPressed: () => context.push(AppRoutes.cart),
            ),
            PopupMenuButton<_MenuAction>(
              onSelected: (action) {
                switch (action) {
                  case _MenuAction.orders:
                    context.push(AppRoutes.orders);
                  case _MenuAction.openStore:
                    context.go(AppRoutes.storeRegister);
                  case _MenuAction.signOut:
                    ref.read(authControllerProvider.notifier).signOut();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _MenuAction.orders,
                  child: Text('طلباتي'),
                ),
                PopupMenuItem(
                  value: _MenuAction.openStore,
                  child: Text('افتح متجرك على Zayyak'),
                ),
                PopupMenuItem(
                  value: _MenuAction.signOut,
                  child: Text('تسجيل الخروج'),
                ),
              ],
            ),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: 'المنتجات'), Tab(text: 'المحلات')],
          ),
        ),
        body: const TabBarView(children: [_ProductsTab(), _StoresTab()]),
      ),
    );
  }
}

class _ProductsTab extends ConsumerStatefulWidget {
  const _ProductsTab();

  @override
  ConsumerState<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<_ProductsTab> {
  final _searchController = TextEditingController();
  String _search = '';
  String? _categoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  CatalogQuery get _query => CatalogQuery(
        categoryId: _categoryId,
        search: _search.isEmpty ? null : _search,
      );

  Future<void> _refresh() async {
    ref.invalidate(catalogProductsProvider(_query));
    await ref.read(catalogProductsProvider(_query).future);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final products = ref.watch(catalogProductsProvider(_query));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'ابحث عن منتج',
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                      },
                    ),
            ),
            onSubmitted: (value) => setState(() => _search = value.trim()),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              ChoiceChip(
                label: const Text('الكل'),
                selected: _categoryId == null,
                onSelected: (_) => setState(() => _categoryId = null),
              ),
              for (final category in categories) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(category.name),
                  selected: _categoryId == category.id,
                  onSelected: (_) => setState(() => _categoryId = category.id),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ProductGrid(products: products, onRefresh: _refresh),
        ),
      ],
    );
  }
}

class _StoresTab extends ConsumerWidget {
  const _StoresTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(catalogStoresProvider);

    return stores.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('لا توجد محلات متاحة حالياً'));
        }
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(catalogStoresProvider);
            await ref.read(catalogStoresProvider.future);
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final store = items[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.storefront_outlined),
                  ),
                  title: Text(store.name),
                  subtitle: Text(
                    store.description == null
                        ? store.city
                        : '${store.city} · ${store.description}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.push(AppRoutes.shop, extra: store),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
