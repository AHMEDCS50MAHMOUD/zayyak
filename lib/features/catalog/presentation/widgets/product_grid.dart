import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/features/catalog/presentation/widgets/product_card.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';

/// Loading / error / empty / grid states for a list of products.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    required this.products,
    required this.onRefresh,
    super.key,
  });

  final AsyncValue<List<Product>> products;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRefresh,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return ListView(
            children: const [
              SizedBox(height: 120),
              Icon(Icons.checkroom_outlined, size: 64),
              SizedBox(height: 12),
              Center(child: Text('لا توجد منتجات مطابقة')),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: ProductCard.gridAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => ProductCard(product: items[index]),
          ),
        );
      },
    );
  }
}
