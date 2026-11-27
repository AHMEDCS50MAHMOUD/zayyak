import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/usecases/set_product_active.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';

class StoreProductsScreen extends ConsumerStatefulWidget {
  const StoreProductsScreen({super.key});

  @override
  ConsumerState<StoreProductsScreen> createState() =>
      _StoreProductsScreenState();
}

class _StoreProductsScreenState extends ConsumerState<StoreProductsScreen> {
  String _query = '';

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setActive(Product product, bool value) async {
    final result = await ref.read(setProductActiveUseCaseProvider)(
      SetProductActiveParams(productId: product.id, isActive: value),
    );
    if (!mounted) return;
    result.match<void>(
      (failure) => _toast(failure.message),
      (_) => ref.invalidate(storeProductsProvider),
    );
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text(
          'سيتم حذف "${product.name}" نهائياً. '
          'إن كنت تريد إخفاءه فقط فأوقف خيار "متاح للبيع".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await ref.read(deleteProductUseCaseProvider)(product.id);
    if (!mounted) return;
    result.match<void>(
      (failure) => _toast(failure.message),
      (_) {
        _toast('تم حذف المنتج');
        ref.invalidate(storeProductsProvider);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(storeProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المنتجات'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(storeProductsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.storeProductForm),
        icon: const Icon(Icons.add),
        label: const Text('منتج جديد'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ابحث باسم المنتج',
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error.toString()),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.invalidate(storeProductsProvider),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
              data: (all) {
                if (all.isEmpty) return const _EmptyState();
                final items = _query.isEmpty
                    ? all
                    : all.where((p) => p.name.contains(_query)).toList();
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return _ProductTile(
                      product: product,
                      onEdit: () => context.push(
                        AppRoutes.storeProductForm,
                        extra: product,
                      ),
                      onDelete: () => _delete(product),
                      onActiveChanged: (value) => _setActive(product, value),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checkroom_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'لا توجد منتجات بعد',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('اضغط "منتج جديد" لإضافة أول منتج'),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onActiveChanged,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onActiveChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stock = product.totalStock;
    final stockLabel = stock == 0
        ? 'نفد المخزون'
        : stock <= 3
            ? 'مخزون منخفض ($stock)'
            : 'المخزون: $stock';
    final stockColor =
        stock <= 3 ? theme.colorScheme.error : theme.colorScheme.onSurface;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Thumbnail(url: product.coverImage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(formatMoney(product.basePrice)),
                    const SizedBox(height: 2),
                    Text(
                      '$stockLabel · ${product.variants.length} خيار',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: stockColor),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Switch(
                    value: product.isActive,
                    onChanged: onActiveChanged,
                  ),
                  Text(
                    product.isActive ? 'متاح' : 'مخفي',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('تعديل')),
                  PopupMenuItem(value: 'delete', child: Text('حذف')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 72,
        height: 72,
        child: url == null || url!.isEmpty
            ? ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.image_outlined),
              )
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
      ),
    );
  }
}
