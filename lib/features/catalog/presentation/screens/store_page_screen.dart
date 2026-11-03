import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_grid.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

/// A store's public page: info + its products.
class StorePageScreen extends ConsumerWidget {
  const StorePageScreen({required this.store, super.key});

  final Store store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = CatalogQuery(storeId: store.id);
    final products = ref.watch(catalogProductsProvider(query));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(store.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18),
                    const SizedBox(width: 4),
                    Text(store.city),
                    const SizedBox(width: 16),
                    const Icon(Icons.local_shipping_outlined, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      store.shippingFee == 0
                          ? 'شحن مجاني'
                          : 'الشحن ${formatMoney(store.shippingFee)}',
                    ),
                  ],
                ),
                if (store.description != null) ...[
                  const SizedBox(height: 8),
                  Text(store.description!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ProductGrid(
              products: products,
              onRefresh: () async {
                ref.invalidate(catalogProductsProvider(query));
                await ref.read(catalogProductsProvider(query).future);
              },
            ),
          ),
        ],
      ),
    );
  }
}
