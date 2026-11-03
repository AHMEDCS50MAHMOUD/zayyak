import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_variant.dart';
import 'package:zayyak/features/products/presentation/widgets/product_options.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  late String _color;
  String? _size;
  int _quantity = 1;

  Product get _product => widget.product;

  List<String> get _colors =>
      ProductOptions.sortColors(_product.variants.map((v) => v.color));

  List<String> get _sizes => ProductOptions.sortSizes(
        _product.variants.where((v) => v.color == _color).map((v) => v.size),
      );

  ProductVariant? _variant(String color, String? size) {
    for (final v in _product.variants) {
      if (v.color == color && v.size == size) return v;
    }
    return null;
  }

  bool _colorInStock(String color) =>
      _product.variants.any((v) => v.color == color && v.stock > 0);

  @override
  void initState() {
    super.initState();
    final colors = _colors;
    _color = colors.firstWhere(_colorInStock, orElse: () => colors.first);
    _size = _firstAvailableSize();
  }

  String? _firstAvailableSize() {
    for (final size in _sizes) {
      if ((_variant(_color, size)?.stock ?? 0) > 0) return size;
    }
    return null;
  }

  void _selectColor(String color) {
    setState(() {
      _color = color;
      final stillAvailable = (_variant(color, _size)?.stock ?? 0) > 0;
      if (!stillAvailable) _size = _firstAvailableSize();
      _quantity = 1;
    });
  }

  Future<void> _addToCart(ProductVariant variant) async {
    final price = variant.priceOverride ?? _product.basePrice;
    await ref.read(cartControllerProvider.notifier).add(
          CartItem(
            variantId: variant.id!,
            productId: _product.id,
            storeId: _product.storeId,
            storeName: _product.storeName ?? 'متجر',
            productName: _product.name,
            size: variant.size,
            color: variant.color,
            unitPrice: price,
            quantity: _quantity,
            maxQuantity: variant.stock,
            imageUrl: _product.colorImages[variant.color] ?? _product.coverImage,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تمت الإضافة إلى السلة'),
        action: SnackBarAction(
          label: 'عرض السلة',
          onPressed: () => context.push(AppRoutes.cart),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = _variant(_color, _size);
    final stock = variant?.stock ?? 0;
    final price = variant?.priceOverride ?? _product.basePrice;
    final imageUrl = _product.colorImages[_color] ?? _product.coverImage;
    final canAdd = variant != null && variant.id != null && stock > 0;

    return Scaffold(
      appBar: AppBar(title: Text(_product.name)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: canAdd ? () => _addToCart(variant) : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(canAdd ? 'أضف إلى السلة' : 'غير متوفر'),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: imageUrl == null
                    ? ColoredBox(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.image_outlined, size: 64),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _product.name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (_product.storeName != null)
                      Text(
                        _product.storeName!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      formatMoney(price),
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: theme.colorScheme.primary),
                    ),
                    if (_product.description != null) ...[
                      const SizedBox(height: 12),
                      Text(_product.description!),
                    ],
                    const SizedBox(height: 20),
                    Text('اللون: $_color', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final color in _colors)
                          ChoiceChip(
                            label: Text(color),
                            avatar: _swatch(color),
                            selected: _color == color,
                            onSelected: _colorInStock(color)
                                ? (_) => _selectColor(color)
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('المقاس', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final size in _sizes)
                          ChoiceChip(
                            label: Text(size),
                            selected: _size == size,
                            onSelected: (_variant(_color, size)?.stock ?? 0) > 0
                                ? (_) => setState(() {
                                      _size = size;
                                      _quantity = 1;
                                    })
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (canAdd) ...[
                      Row(
                        children: [
                          Text('الكمية', style: theme.textTheme.titleSmall),
                          const SizedBox(width: 16),
                          QuantityStepper(
                            value: _quantity,
                            max: stock,
                            onChanged: (v) => setState(() => _quantity = v),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            stock <= 3 ? 'متبقي $stock فقط' : '',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.error),
                          ),
                        ],
                      ),
                    ] else
                      Text(
                        'هذا الخيار غير متوفر حالياً',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.error),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _swatch(String color) {
    final value = ProductOptions.colorSwatches[color];
    if (value == null) return null;
    return CircleAvatar(
      radius: 8,
      backgroundColor: value,
      child: value == Colors.white
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black26),
              ),
              child: const SizedBox.expand(),
            )
          : null,
    );
  }
}
